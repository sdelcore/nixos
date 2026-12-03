import json
import pathlib
import re
import sys
import urllib.error
import urllib.parse
import urllib.request

BASE = "https://tasks.sdelcore.com"
SECRET = pathlib.Path("/var/lib/opnix/secrets/kaneoApiKey")
ID = r"[A-Za-z0-9_-]{1,128}"


def endpoint(raw):
    url = urllib.parse.urlsplit(raw)
    if url.scheme != "https" or url.netloc != "tasks.sdelcore.com" or url.query or url.fragment:
        raise ValueError("Not a Kaneo task link")
    match = re.fullmatch(rf"/dashboard/workspace/({ID})/project/({ID})/task/({ID})/?", url.path)
    if match:
        return "/api/task/" + urllib.parse.quote(match.group(3), safe=""), match.groups()
    match = re.fullmatch(rf"/({ID})/task/([A-Za-z0-9_-]+-\d+)(?:/[^/]*)?/?", url.path)
    if match:
        return "/api/task/by-ticket-id/" + urllib.parse.quote(match.group(2), safe="") + "?" + urllib.parse.urlencode({"workspaceSlug": match.group(1)}), None
    raise ValueError("Not a Kaneo task link")


class NoRedirect(urllib.request.HTTPRedirectHandler):
    def redirect_request(self, *args, **kwargs):
        return None


def lookup(raw):
    path, ids = endpoint(raw)
    token = SECRET.read_text().strip()
    request = urllib.request.Request(BASE + path, headers={"Authorization": "Bearer " + token})
    with urllib.request.build_opener(NoRedirect).open(request, timeout=8) as response:
        task = json.load(response)
    if ids and (task.get("workspaceId"), task.get("projectId"), task.get("id")) != ids:
        raise ValueError("Task does not belong to this project")
    return {"title": task["title"], "status": task["status"], "assignee": task.get("assigneeName"), "number": task.get("number"), "url": raw}


def main():
    try:
        raw = sys.stdin.read(4097)
        if len(raw) > 4096:
            raise ValueError("Link is too long")
        print(json.dumps(lookup(raw.strip())))
    except (ValueError, KeyError, OSError, urllib.error.URLError):
        print(json.dumps({"error": "Unable to load task. Check the link and Kaneo access."}))
        sys.exit(1)


if __name__ == "__main__":
    main()
