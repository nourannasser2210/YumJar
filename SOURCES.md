# Sources and adaptation

| Source | Use | License or provenance |
|---|---|---|
| [Flutter SDK](https://github.com/flutter/flutter) | Local 3.44.9 templates, Navigator, animations and Material controls. Customized Android permissions and Gradle memory budget. | BSD-3-Clause |
| [sensors_plus](https://github.com/fluttercommunity/plus_plugins/tree/main/packages/sensors_plus) | Inspected official Dart stream and Android Kotlin plugin sources for local offline checks. App calls accelerometerEventStream and handles navigation, threshold and cooldown itself. | BSD-3-Clause |
| [Hive](https://pub.dev/packages/hive) and [hive_flutter](https://pub.dev/packages/hive_flutter) | Used local packages and checked initFlutter implementation. JSON-compatible maps avoid adapters. | Apache-2.0 |
| [http](https://pub.dev/packages/http) | Client injection, UTF-8 JSON and mock responses. | BSD-3-Clause |
| [TheMealDB](https://www.themealdb.com/api.php) | Educational v1 recipe name, ingredient, category and ID queries. | External service, test key 1. Review provider conditions before release. |
| [DummyJSON](https://dummyjson.com/docs/recipes) | Endpoint and fields from supplied api/README.md and recipe_api_reference.dart. Added timeout handling, validation and caching. No recipe photo redistribution. | External service, endpoint inspected separately in a browser request, local DNS unavailable |
| [Poppins](https://github.com/google/fonts/tree/main/ofl/poppins) and [Fredoka](https://github.com/google/fonts/tree/main/ofl/fredoka) | Bundled regular and bold Poppins plus variable Fredoka for branding. | SIL OFL 1.1, notices in assets/fonts |
| Supplied YumJar_Asset_Pack | UI overview, eight handoff cards, asset map, shared contract and original PNG/SVG artwork. G badge is illustrative. | Supplied team materials |

Online links identify upstream projects. Flutter, HTTP and Hive were inspected locally. No external application was copied.
