<?php
declare(strict_types=1);

function showErrorImpl(\Throwable $e): string
{
    return (string) $e;
}

function error(string $msg): \Exception
{
    return new \Exception($msg);
}

function errorWithCause(string $msg, mixed $cause): \Exception
{
    return new \Exception($msg, 0, $cause instanceof \Throwable ? $cause : null);
}

function errorWithName(string $msg, string $name): \Exception
{
    return new class ($msg, $name) extends \Exception {
        public function __construct(string $message, public string $name)
        {
            parent::__construct($message);
        }
    };
}

function message(\Throwable $e): string
{
    return $e->getMessage();
}

function name(\Throwable $e): string
{
    return isset($e->name) && \is_string($e->name) ? $e->name : \get_class($e);
}

function stackImpl(callable $just, mixed $nothing, \Throwable $e): mixed
{
    return $just($e->getTraceAsString());
}

function throwException(\Throwable $e): never
{
    throw $e;
}

function catchException(callable $c, callable $t): mixed
{
    try {
        return $t();
    } catch (\Throwable $e) {
        return $c($e);
    }
}
