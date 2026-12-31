# Online Examination Tool

A historical PHP examination-tool project with sign-in, signup, category browsing and quiz pages.

**Legacy project; not supported for production or Internet-facing operation.** Do not use real account/student data or reuse historical credentials. Supported-runtime, authentication, authorization and upload hardening remain outstanding.

## Database schema

The [independent empty schema](db/schema.sql) defines three proposed tables based on the source references. It does not contain real data or restore historical accounts. See the [schema contract and database-only test](docs/SCHEMA_AND_PREVIEW.md).

## Screenshots

The [historical screenshot directory](screens/) remains for reference; its contents are not revalidated. For the fresh offline landing-page screenshot, follow the [reproduction instructions](docs/SCHEMA_AND_PREVIEW.md#screenshot-issue-2) or view the artifact in [Actions](https://github.com/Akshat4112/online-examination-tool/actions/workflows/independent-fixture.yml). This preview renders only the original blank landing-page forms, with no database or application backend.

Neither the schema nor the preview is a security certification or permission to expose the old application.
