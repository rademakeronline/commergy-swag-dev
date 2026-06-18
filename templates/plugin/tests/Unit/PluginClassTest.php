<?php declare(strict_types=1);

namespace __NAMESPACE__\Tests\Unit;

use __NAMESPACE__\__PLUGIN_NAME__;
use PHPUnit\Framework\TestCase;
use Shopware\Core\Framework\Plugin;

class PluginClassTest extends TestCase
{
    public function testPluginExtendsShopwarePlugin(): void
    {
        static::assertInstanceOf(Plugin::class, new __PLUGIN_NAME__(true, __DIR__));
    }
}
