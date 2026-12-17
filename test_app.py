import re
import unittest

from app import app


class PortfolioTests(unittest.TestCase):
    def setUp(self):
        self.client = app.test_client()
        response = self.client.get("/")
        self.assertEqual(response.status_code, 200)
        self.page = response.text

    def test_internal_links(self):
        for anchor in re.findall(r'href="#([^"]+)"', self.page):
            self.assertEqual(self.page.count(f'id="{anchor}"'), 1, anchor)

    def test_local_assets(self):
        for path in set(re.findall(r'"(/static/[^"]+)"', self.page)):
            with self.client.get(path) as response:
                self.assertEqual(response.status_code, 200, path)
