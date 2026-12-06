<?php

require_once __DIR__ . '/webhook_security.php';

$checks = 0;
function expect($condition, $message) {
	global $checks;
	$checks++;
	if (!$condition) {
		throw new \RuntimeException($message);
	}
}

$body = '{"action":"opened","title":"Тест"}';
$secret = 'test-only-secret';
$sha256 = 'sha256=' . hash_hmac('sha256', $body, $secret);
$sha1 = 'sha1=' . hash_hmac('sha1', $body, $secret);
expect(webhook_signature_matches($body, $secret, $sha256), 'Valid SHA-256 signature');
expect(webhook_signature_matches($body, $secret, null, $sha1), 'Legacy SHA-1 signature');
expect(!webhook_signature_matches($body . ' ', $secret, $sha256), 'Tampered body');
expect(!webhook_signature_matches($body, 'other-secret', $sha256), 'Wrong secret');
expect(!webhook_signature_matches($body, $secret, null), 'Missing signatures');
expect(!webhook_signature_matches($body, '', $sha256), 'Missing secret');
foreach (array('', 'sha256=', $sha256 . "\n", str_replace('sha256=', 'md5=', $sha256), array($sha256)) as $invalid) {
	expect(!webhook_signature_matches($body, $secret, $invalid, $sha1), 'No SHA-256 downgrade');
}
expect(!webhook_signature_matches($body, $secret, null, 'md5=' . hash_hmac('md5', $body, $secret)), 'No caller-selected algorithms');

foreach (array('https://api.github.com/repos/owner/repo/pulls/1', 'https://API.GITHUB.COM:443/search/issues?q=test') as $url) {
	expect(webhook_is_github_api_url($url), 'Allow GitHub API origin');
}
foreach (array(
	'http://api.github.com/repos/owner/repo',
	'file:///etc/passwd',
	'https://127.0.0.1/',
	'https://api.github.com.evil.example/',
	'https://api.github.com@evil.example/',
	'https://user:password@api.github.com/',
	'https://api.github.com:444/',
	'https://api.github.com./',
	'https://api.github.com/path#fragment',
	"https://api.github.com/\r\nInjected: value",
	'https://api.github.com\@evil.example/',
	null, array()
) as $url) {
	expect(!webhook_is_github_api_url($url), 'Reject unsafe GitHub API URL');
}

$payload = array('action' => 'closed', 'pull_request' => array(
	'merged' => true,
	'base' => array('ref' => 'master', 'repo' => array('full_name' => 'owner/repo'))
));
expect(webhook_can_auto_update($payload, 'Owner/Repo', 'master'), 'Configured repository may update');
expect(!webhook_can_auto_update($payload, 'other/repo', 'master'), 'Other repository cannot update');
expect(!webhook_can_auto_update($payload, 'owner/repo', 'develop'), 'Other branch cannot update');
$payload['pull_request']['merged'] = false;
expect(!webhook_can_auto_update($payload, 'owner/repo', 'master'), 'Unmerged PR cannot update');
$payload['pull_request']['merged'] = 'true';
expect(!webhook_can_auto_update($payload, 'owner/repo', 'master'), 'Merged flag must be boolean');
$payload['pull_request']['base']['repo']['full_name'] = array('owner/repo');
expect(!webhook_can_auto_update($payload, 'owner/repo', 'master'), 'Malformed repository is rejected');
expect(!webhook_can_auto_update(null, 'owner/repo', 'master'), 'Missing payload is rejected');

echo "$checks security checks passed\n";
