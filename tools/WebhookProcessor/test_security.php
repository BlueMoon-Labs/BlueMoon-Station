<?php

define('WEBHOOK_PROCESSOR_LIBRARY_ONLY', true);
require_once __DIR__ . '/github_webhook_processor.php';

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

// Intercept HTTPS locally: exercise get_diff's real origin check and headers
// without contacting GitHub or transmitting a real credential.
class DiffTransportFixture {
	public $context;
	public static $url;
	public static $options;
	private $offset = 0;
	public function stream_open($path, $mode, $options, &$opened_path) {
		self::$url = $path;
		self::$options = stream_context_get_options($this->context);
		return true;
	}
	public function stream_read($count) {
		$chunk = substr('fixture diff', $this->offset, $count);
		$this->offset += strlen($chunk);
		return $chunk;
	}
	public function stream_eof() { return $this->offset >= strlen('fixture diff'); }
	public function stream_stat() { return array(); }
}
$hadHttps = in_array('https', stream_get_wrappers(), true);
if ($hadHttps) {
	stream_wrapper_unregister('https');
}
stream_wrapper_register('https', DiffTransportFixture::class);
try {
	$apiKey = 'test-only-token';
	$github_diff = null;
	$url = 'https://api.github.com/repos/owner/repo/pulls/1';
	expect(get_diff(array('pull_request' => array('url' => $url))) === 'fixture diff', 'Authenticated diff fetched');
	expect(DiffTransportFixture::$url === $url, 'Validated diff URL is used');
	$options = DiffTransportFixture::$options['http'];
	expect(strpos($options['header'], 'Authorization: token test-only-token') !== false, 'Diff includes configured API token');
	expect(strpos($options['header'], 'Accept: application/vnd.github.diff') !== false, 'Diff media type preserved');
	expect(strpos($options['header'], 'User-Agent: ') !== false, 'User-Agent preserved');
	expect($options['follow_location'] === 0 && $options['max_redirects'] === 0, 'Authenticated diff never follows redirects');
	$github_diff = null;
	DiffTransportFixture::$url = null;
	try {
		get_diff(array('pull_request' => array('url' => 'https://attacker.example/steal')));
		throw new \RuntimeException('Untrusted diff origin accepted');
	} catch (\InvalidArgumentException $expected) {
		expect(DiffTransportFixture::$url === null, 'Untrusted diff origin is rejected before transport');
	}
} finally {
	if ($hadHttps) {
		stream_wrapper_restore('https');
	} else {
		stream_wrapper_unregister('https');
	}
}

echo "$checks security checks passed\n";
