import type { INestApplication } from '@nestjs/common';
import { DocumentBuilder, SwaggerModule, type OpenAPIObject } from '@nestjs/swagger';

/** The OpenAPI 3.1 contract (ADR-11). The Flutter client is generated from it (ADR-13). */
export function buildOpenApi(app: INestApplication): OpenAPIObject {
  const config = new DocumentBuilder()
    .setTitle('GigConnect API')
    .setVersion('0.1.0')
    .setOpenAPIVersion('3.1.0')
    .addBearerAuth()
    .build();
  // Operation ids are the method names, so the generated Dart client reads `identity.logIn(...)`.
  return SwaggerModule.createDocument(app, config, { operationIdFactory: (_controller, method) => method });
}
