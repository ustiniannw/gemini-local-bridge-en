# Source and runtime publication

Publish source files directly at the repository root, including .gitignore and .gitattributes. Attach a separate runtime ZIP if needed. Do not upload a configured installation or the parent working directory.

Source includes code, deployment guides, templates, requirements, and licenses. Runtime adds urllib3 and cloudflared with licenses. Neither should contain Bridge, Python, real credentials, local settings, project data, execution records, logs, screenshots, or machine/build snapshots.

Before publication, inspect files and ZIP members, confirm source/runtime consistency and document links, and check for credentials. Keep operation results in private working files. Ignore rules do not erase secrets from Git history.

Preserve MIT and third-party licenses. Review [Bridge redistribution guidance](../verification/bridge-redistribution.md) before bundling upstream software. See [GitHub releases](https://docs.github.com/en/repositories/releasing-projects-on-github/about-releases) and [large-file guidance](https://docs.github.com/en/repositories/working-with-files/managing-large-files/about-large-files-on-github) for current upload limits.

Describe deployment requirements and expected behavior accurately. Ask users to validate actual Gemini calls, file operations, and restart recovery on their installation. Do not publish personal deployment stories or execution details as proof.

## Upload selection

Upload the contents of this source folder to the repository. Attach only the Windows runtime ZIP to the matching GitHub Release. GitHub generates source ZIP/tar.gz downloads from the tag; avoid another manual source ZIP. Keep the runtime intact and do not combine its dependencies with a different source version.
