<?php declare(strict_types=1);

$autoloadFiles = [
    __DIR__ . '/../vendor/autoload.php',
    __DIR__ . '/../../../../vendor/autoload.php',
    '/var/www/html/vendor/autoload.php',
];

foreach ($autoloadFiles as $autoloadFile) {
    if (is_file($autoloadFile)) {
        require $autoloadFile;
        spl_autoload_register(static function (string $class): void {
            $prefix = '__NAMESPACE__\\';
            if (!str_starts_with($class, $prefix)) {
                return;
            }

            $relative = substr($class, strlen($prefix));
            $path = __DIR__ . '/../src/' . str_replace('\\', '/', $relative) . '.php';
            if (is_file($path)) {
                require $path;
            }
        });
        return;
    }
}

throw new RuntimeException('Could not find Composer autoload.php for tests.');
