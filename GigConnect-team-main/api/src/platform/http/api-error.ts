import { HttpException, HttpStatus } from '@nestjs/common';

/** Error body the app can branch on: a stable `code` plus a readable message. */
export function apiError(
  status: HttpStatus,
  code: string,
  message: string,
  extra: Record<string, unknown> = {},
): HttpException {
  return new HttpException({ statusCode: status, code, message, ...extra }, status);
}
