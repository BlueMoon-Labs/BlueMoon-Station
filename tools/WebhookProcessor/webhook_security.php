<?php

// Prefer GitHub's SHA-256 header. A malformed modern signature must never fall
// back to a legacy header supplied in the same request.
function webhook_signature_matches($body, $secret, $sha256, $sha1 = null) {
	if (!is_string($body) || !is_string($secret) || $secret === '') {
		return false;
	}
	if ($sha256 !== null) {
		return is_string($sha256)
			&& preg_match('/\Asha256=[a-f0-9]{64}\z/', $sha256) === 1
			&& hash_equals(hash_hmac('sha256', $body, $secret), substr($sha256, 7));
	}
	return is_string($sha1)
		&& preg_match('/\Asha1=[a-f0-9]{40}\z/', $sha1) === 1
		&& hash_equals(hash_hmac('sha1', $body, $secret), substr($sha1, 5));
}

// Only this origin may receive the GitHub token. Redirects must also be
// disabled by the HTTP transport, as their destination is outside this check.
function webhook_is_github_api_url($url) {
	if (!is_string($url) || preg_match('/[\x00-\x20\x7f\\\\]/', $url)) {
		return false;
	}
	$parts = parse_url($url);
	return is_array($parts)
		&& isset($parts['scheme'], $parts['host'])
		&& strtolower($parts['scheme']) === 'https'
		&& strtolower($parts['host']) === 'api.github.com'
		&& (!isset($parts['port']) || $parts['port'] === 443)
		&& !isset($parts['user']) && !isset($parts['pass'])
		&& !isset($parts['fragment']);
}

function webhook_can_auto_update($payload, $repository, $branch) {
	$source = $payload['pull_request']['base']['repo']['full_name'] ?? null;
	return is_array($payload)
		&& ($payload['action'] ?? null) === 'closed'
		&& ($payload['pull_request']['merged'] ?? null) === true
		&& is_string($repository) && $repository !== ''
		&& is_string($source) && strcasecmp($source, $repository) === 0
		&& ($payload['pull_request']['base']['ref'] ?? null) === $branch;
}
