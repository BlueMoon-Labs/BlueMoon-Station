# GitHub webhook processor

Configure a unique `$hookSecret` and a GitHub API token in `secret.php`. The
committed values are examples and the handler refuses the example hook secret.
Keep the deployment's `secret.php` outside public source distribution.

Configure GitHub to sign deliveries with `X-Hub-Signature-256` (HMAC-SHA-256).
The legacy `X-Hub-Signature` (HMAC-SHA-1) remains supported for existing hooks
when the SHA-256 header is absent. An invalid SHA-256 header is always rejected,
even if a valid legacy header is also present. The handler accepts only POST
requests, authenticates the raw body, and limits it to GitHub's 25 MiB maximum.
JSON objects and GitHub's form-encoded `payload` format are supported.

The API token is sent only to `https://api.github.com`, with redirects disabled.
Diffs are fetched with the configured API token from the validated GitHub API
endpoint. The entry point contains its security helpers, so legacy self-update
installs everything it needs alongside the existing `secret.php`. If live tracking is
enabled, only a merged PR against `$tracked_branch` in `$repoOwnerAndName` can
trigger an update. All repositories sharing the hook secret are still eligible
for announcements according to the configured filters.

Run the security regression checks with:

```sh
php tools/WebhookProcessor/test_security.php
python3 tools/WebhookProcessor/test_webhook.py
```

The integration tests start temporary local servers with test credentials and
never call the GitHub or Discord APIs. Set `PHP_EXE` if PHP is not on `PATH`.
