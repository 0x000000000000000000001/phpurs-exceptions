module Test.Main where

import Prelude

import Data.Either (Either(..))
import Data.Maybe (isJust)
import Effect (Effect)
import Effect.Console (log)
import Effect.Exception (catchException, error, message, name, stack, throw, throwException, try)
import Effect.Exception.Unsafe (unsafeThrow, unsafeThrowException)
import Test.Assert (assert, assertEqual)

main :: Effect Unit
main = do
  log "Effect.Exception: error constructors and accessors"
  let e = error "something went wrong"
  assertEqual { expected: "something went wrong", actual: message e }
  assert $ name e /= ""
  assert $ isJust (stack e)
  assert $ show e /= ""

  log "Effect.Exception: try on success and failure"
  ok <- try (pure 42)
  case ok of
    Right n -> assertEqual { expected: 42, actual: n }
    Left _ -> assert false

  bad <- try (throw "boom" :: Effect Int)
  case bad of
    Left err -> assertEqual { expected: "boom", actual: message err }
    Right _ -> assert false

  bad2 <- try (throwException (error "explicit error") :: Effect Int)
  case bad2 of
    Left err -> assertEqual { expected: "explicit error", actual: message err }
    Right _ -> assert false

  log "Effect.Exception: catchException and nested rethrow"
  recovered <- catchException (\err -> pure ("caught: " <> message err)) do
    _ <- throw "inner failure"
    pure "unreachable"
  assertEqual { expected: "caught: inner failure", actual: recovered }

  nested <- catchException (\err -> pure ("outer: " <> message err)) do
    catchException (\err -> throw ("rethrown: " <> message err)) do
      throw "root"
  assertEqual { expected: "outer: rethrown: root", actual: nested }

  log "Effect.Exception.Unsafe: unsafeThrow and unsafeThrowException"
  u1 <- try (pure unit >>= \_ -> pure (unsafeThrow "pure boom" :: Int))
  case u1 of
    Left err -> assertEqual { expected: "pure boom", actual: message err }
    Right _ -> assert false

  u2 <- try (pure unit >>= \_ -> pure (unsafeThrowException (error "pure ex") :: Int))
  case u2 of
    Left err -> assertEqual { expected: "pure ex", actual: message err }
    Right _ -> assert false

  log "All Effect.Exception tests passed."
