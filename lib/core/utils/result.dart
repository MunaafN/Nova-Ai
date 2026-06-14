import '../errors/failures.dart';

sealed class Result<S, F extends Failure> {
  const Result();

  bool get isSuccess => this is Success<S, F>;
  bool get isFailure => this is FailureResult<S, F>;

  S? get successValue => switch (this) {
    Success(value: final v) => v,
    FailureResult() => null,
  };

  F? get failureValue => switch (this) {
    Success() => null,
    FailureResult(failure: final f) => f,
  };

  T fold<T>({
    required T Function(S value) onSuccess,
    required T Function(F failure) onFailure,
  }) {
    return switch (this) {
      Success(value: final v) => onSuccess(v),
      FailureResult(failure: final f) => onFailure(f),
    };
  }
}

class Success<S, F extends Failure> extends Result<S, F> {
  final S value;
  const Success(this.value);
}

class FailureResult<S, F extends Failure> extends Result<S, F> {
  final F failure;
  const FailureResult(this.failure);
}
