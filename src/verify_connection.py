"""Read-only staged MCP diagnostics. Never prints URLs, credentials or tool data."""
import argparse
import http.client
import json
import socket
import ssl
import sys
import time
import urllib.error
import urllib.request

from settings import load_settings
from sse import data_value, events

LABELS = {
    'configuration': 'Configuration and credential URL format',
    'bridge': 'Local Bridge TCP listener',
    'proxy': 'Local compatibility proxy TCP listener',
    'initialize': 'Public HTTPS MCP initialization',
    'local_initialize': 'Local MCP initialization',
    'notification': 'MCP initialized notification',
    'stream': 'Optional GET event stream',
    'tools': 'Tool discovery',
    'status': 'bridge_status read-only call',
    'projects': 'list_projects read-only call',
}
ADVICE = {
    'configuration': 'Open Status, fix the indicated local file privately, then run this check again. Stop remains available.',
    'bridge': 'Start your complete Bridge installation and confirm its MCP port matches local configuration.',
    'proxy': 'Start this folder from the manager. If the port is occupied, identify the owner before changing ports.',
    'public': 'If local check passes, inspect the tunnel/ingress route, connector logs and HTTP proxy settings. Compare Direct public check; do not change system settings blindly.',
    'local': 'Inspect this folder proxy log and Bridge status; confirm the complete Gemini URL is current. Restart the relay after changing its URL path or ports.',
    'auth': 'Check the saved Gemini-specific URL and Bridge authorization. For public requests also inspect provider access rules; HTTP 401/403 alone does not identify which service rejected it.',
    'gateway': 'Check tunnel connector registration and that ingress targets the proxy port. A gateway error does not prove the precise failing component.',
    'tls': 'Check certificate trust, system time and your HTTP proxy route; retain TLS certificate verification.',
    'protocol': 'Check ingress for login/challenge pages or SSE buffering, and compare the Bridge/proxy versions. Do not post response bodies or credential URLs.',
}


class NoRedirect(urllib.request.HTTPRedirectHandler):
    def redirect_request(self, req, fp, code, msg, headers, newurl):
        return None


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--public', action='store_true', help='Check saved public HTTPS endpoint')
    parser.add_argument('--direct', action='store_true', help='Bypass system HTTP proxies for this check only')
    parser.add_argument('--timeout', type=float, default=40, help='Per-network-operation timeout in seconds (default 40)')
    parser.add_argument('--json', action='store_true', help='Print safe structured timing/status results only')
    args = parser.parse_args()
    if not 0 < args.timeout <= 330:
        parser.error('timeout must be greater than zero and at most 330 seconds')
    headers = {'User-Agent': 'Gemini-Local-Bridge-Check', 'Accept': 'application/json, text/event-stream',
               'Content-Type': 'application/json', 'Mcp-Protocol-Version': '2025-11-25'}
    stream = None
    opener = None
    url = None
    started = time.monotonic()
    stage_started = started
    stage = 'configuration'
    report = {'route': 'public' if args.public else 'local', 'steps': [], 'ok': False}

    def begin(name):
        nonlocal stage, stage_started
        stage, stage_started = name, time.monotonic()
        if not args.json:
            print(f'[{len(report["steps"])+1}] {LABELS[name]} ...', flush=True)

    def done(note=None):
        elapsed = round(time.monotonic()-stage_started, 3)
        report['steps'].append({'stage':stage, 'ok':True, 'seconds':elapsed, 'note':note})
        if not args.json:
            print(f'  OK ({elapsed:.3f}s)' + (f' [{note}]' if note else ''), flush=True)

    def call(method, params=None, request_id=None):
        payload = {'jsonrpc':'2.0', 'method':method}
        if request_id is not None: payload['id'] = request_id
        if params is not None: payload['params'] = params
        with opener.open(urllib.request.Request(url, data=json.dumps(payload).encode(), headers=headers), timeout=args.timeout) as response:
            if response.headers.get('Mcp-Session-Id'):
                headers['Mcp-Session-Id'] = response.headers['Mcp-Session-Id']
            if request_id is None:
                if response.status != 202: raise ValueError('Notification rejected')
                return None
            content_type = response.headers.get_content_type()
            if content_type == 'application/json':
                message = json.load(response)
            elif content_type == 'text/event-stream':
                for lines in events(response):
                    if any(line.partition(b':')[0] == b'retry' for line in lines):
                        raise ValueError('Unsupported SSE retry')
                    data = data_value(lines)
                    if not data: continue
                    message = json.loads(data)
                    if isinstance(message, dict) and message.get('id') == request_id: break
                else: raise ValueError('Matching reply missing')
            else: raise ValueError('Expected JSON or SSE')
            if not isinstance(message, dict) or message.get('id') != request_id or 'error' in message:
                raise ValueError('Invalid reply or RPC error')
            result = message.get('result')
            if not isinstance(result, dict) or result.get('isError'):
                raise ValueError('Invalid result or tool error')
            return result

    try:
        begin('configuration')
        config, endpoint, parsed = load_settings()
        done()
        for name, port in [('bridge',config['bridge_port']), ('proxy',config['proxy_port'])]:
            begin(name)
            with socket.create_connection(('127.0.0.1',port), timeout=min(args.timeout,5)): pass
            done()
        url = endpoint if args.public else f"http://127.0.0.1:{config['proxy_port']}{parsed.path}"
        proxy = urllib.request.ProxyHandler({}) if args.direct or not args.public else urllib.request.ProxyHandler()
        opener = urllib.request.build_opener(proxy, NoRedirect())
        begin('initialize' if args.public else 'local_initialize')
        result = call('initialize', {'protocolVersion': headers['Mcp-Protocol-Version'], 'capabilities': {},
                      'clientInfo': {'name':'gemini-local-bridge-check','version':'0.2.4'}}, 'init')
        protocol = result.get('protocolVersion')
        if not isinstance(protocol,str) or not protocol or '\r' in protocol or '\n' in protocol:
            raise ValueError('Invalid negotiated protocol version')
        headers['Mcp-Protocol-Version'] = protocol
        done()
        begin('notification')
        call('notifications/initialized')
        done()
        begin('stream')
        try:
            stream = opener.open(urllib.request.Request(url,headers=dict(headers,Accept='text/event-stream')), timeout=args.timeout)
        except urllib.error.HTTPError as error:
            if error.code != 405: raise
            error.close()
            done('HTTP 405: optional stream')
        else:
            if stream.status != 200 or stream.headers.get_content_type() != 'text/event-stream':
                raise ValueError('Unexpected GET stream response')
            done('open; not waiting for idle events')
        begin('tools')
        tools = call('tools/list',{},'tools').get('tools')
        if not isinstance(tools,list) or not {'bridge_status','list_projects'} <= {tool.get('name') for tool in tools if isinstance(tool,dict)}:
            raise ValueError('Required Bridge tools missing')
        report['tool_count'] = len(tools)
        done()
        for name, tool in [('status','bridge_status'), ('projects','list_projects')]:
            begin(name)
            call('tools/call',{'name':tool,'arguments':{}},name)
            done()
        report['ok'] = True
    except (OSError,ValueError,KeyError,TypeError,http.client.HTTPException) as error:
        elapsed = round(time.monotonic()-stage_started,3)
        advice = ADVICE.get(stage,ADVICE['public' if args.public else 'local'])
        reason = 'invalid_configuration' if stage=='configuration' else 'invalid_response'
        if stage not in ('configuration','bridge','proxy') and isinstance(error,(ValueError,KeyError,TypeError,http.client.HTTPException)):
            advice = ADVICE['protocol']
        if isinstance(error,urllib.error.HTTPError):
            reason = f'http_{error.code}'
            if error.code in (401,403): advice=ADVICE['auth']
            elif error.code in (502,503,504,530): advice=ADVICE['gateway']
            elif 300 <= error.code < 400: advice=ADVICE['protocol']
            error.close()
        elif isinstance(error,(TimeoutError,socket.timeout)) or isinstance(getattr(error,'reason',None),TimeoutError):
            reason = 'timeout'
        elif isinstance(error,ssl.SSLError) or isinstance(getattr(error,'reason',None),ssl.SSLError):
            reason,advice = 'tls_error',ADVICE['tls']
        elif isinstance(error,ConnectionRefusedError) or isinstance(getattr(error,'reason',None),ConnectionRefusedError):
            reason = 'connection_refused'
        elif isinstance(error,socket.gaierror) or isinstance(getattr(error,'reason',None),socket.gaierror):
            reason = 'dns_error'
        elif isinstance(error,OSError) and stage!='configuration':
            reason = 'network_error'
        report['steps'].append({'stage':stage,'ok':False,'seconds':elapsed,'reason':reason,'advice':advice})
        if not args.json:
            print(f'  FAIL ({elapsed:.3f}s): {reason}\n  {advice}',flush=True)
    finally:
        if stream: stream.close()
        if opener and headers.get('Mcp-Session-Id'):
            try:
                with opener.open(urllib.request.Request(url,headers=headers,method='DELETE'),timeout=min(args.timeout,15)): pass
            except (OSError,http.client.HTTPException):
                report['cleanup'] = 'not_confirmed'
                if not args.json: print('Session cleanup not confirmed; no credential details printed.',flush=True)
    report['seconds'] = round(time.monotonic()-started,3)
    if args.json:
        print(json.dumps(report,ensure_ascii=True),flush=True)
    else:
        print(('PASS' if report['ok'] else 'FAIL')+f': {report["seconds"]:.3f}s total. '+
              'Diagnostic read-only checks only; Gemini authorization, writes and reboot recovery require separate acceptance.',flush=True)
    return 0 if report['ok'] else 1


if __name__=='__main__': sys.exit(main())
