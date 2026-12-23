## 0.3.0

### Breaking changes

- `Failure.server` now has an optional `code`. Creating it is unchanged, but the `server` callback of `Failure.when`, `maybeWhen` and `whenOrNull` receives it as a second parameter: `server: (message) => ...` becomes `server: (message, code) => ...`.

### New features

- Added `codeExtractor` to `DioAdapter`, which reads the server's error code from the response body into `ServerFailure.code`.

### Fixes

- `DioAdapter` now falls back to the built-in message extraction when `messageExtractor` returns `null`. It used to fall back to Dio's own technical message, or to `Unauthorized` on a 401.

## 0.2.0

### Breaking changes

- Renamed concrete class `DataError<T>` to `DataFailure<T>`. The `DataState.failure()` factory constructor is unchanged, but any code that pattern-matches directly on `DataError` (e.g. `is DataError`, `case DataError()`) must be updated to `DataFailure`.

### New features

- Added `PaginationMetadataX` extension on `PaginationMetadata` with `.skip`, `.limit`, and `.nextPage` convenience getters.

## 0.1.0

- Initial release.
- `Result<T>` sealed type with `Ok` and `Err` variants.
- `Failure` sealed type: `network`, `auth`, `server`, `unknown`, `validation`.
- `DataState<T>`, `ActionState<T>`, `PaginatedDataState<T>` async state machines.
- `PaginationMetadata` for paginated list state.
- `AsyncUseCase`, `AsyncUseCaseNoParams`, `SyncUseCase`, `SyncUseCaseNoParams` interfaces.
- `ApiGuard.run()` with abstract `ApiAdapter` interface.
- `DioAdapter` — bundled Dio implementation of `ApiAdapter`.