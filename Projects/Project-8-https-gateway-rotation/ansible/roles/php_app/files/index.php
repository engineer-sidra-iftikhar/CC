<?php
echo "<h1>PHP-FPM site</h1><p>role=php version=1.0</p>";
echo "<p>PHP " . PHP_VERSION . "</p>";
echo "<p>Forwarded proto: " . htmlspecialchars($_SERVER['HTTP_X_FORWARDED_PROTO'] ?? 'none') . "</p>\n";
