import importlib.util
import io
import json
import pathlib
import unittest
from unittest.mock import patch

spec = importlib.util.spec_from_file_location("kaneo_task", pathlib.Path(__file__).with_name("task.py"))
task = importlib.util.module_from_spec(spec)
spec.loader.exec_module(task)


class Response(io.BytesIO):
    def __enter__(self):
        return self

    def __exit__(self, *args):
        self.close()


class Tests(unittest.TestCase):
    def test_invalid_urls_rejected(self):
        for url in ("https://tasks.sdelcore.com.evil/w/task/DEV-1", "http://tasks.sdelcore.com/w/task/DEV-1", "https://tasks.sdelcore.com/w/task/DEV-1?x=1"):
            with self.subTest(url=url), self.assertRaises(ValueError):
                task.endpoint(url)

    def test_project_and_workspace_must_match(self):
        url = "https://tasks.sdelcore.com/dashboard/workspace/w/project/p/task/t"
        payload = json.dumps({"workspaceId": "other", "projectId": "p", "id": "t", "title": "Private", "status": "done"}).encode()
        with patch.object(task.SECRET.__class__, "read_text", return_value="test-key"), patch.object(task.urllib.request, "build_opener") as opener:
            opener.return_value.open.return_value = Response(payload)
            with self.assertRaises(ValueError):
                task.lookup(url)

    def test_ticket_link(self):
        path, ids = task.endpoint("https://tasks.sdelcore.com/team/task/DEV-123")
        self.assertEqual(path, "/api/task/by-ticket-id/DEV-123?workspaceSlug=team")
        self.assertIsNone(ids)


if __name__ == "__main__":
    unittest.main()
