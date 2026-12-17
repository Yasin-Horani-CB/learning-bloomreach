# Learning Bloomreach (brXM) – "Reviews"

A hands-on learning project for **Bloomreach Experience Manager (brXM)**, formerly Hippo CMS, built step by step by a Java / Spring Boot developer.

The project is a small product-review site. Each stage adds one new brXM concept, with the goal of understanding the **architecture** and the **request flow** of brXM with Java.

| | |
|---|---|
| **brXM version** | 16.1.1 (public archetype) |
| **Java** | 17 |
| **Maven** | 3.9+ |
| **Docs** | <https://docs.content.bloomreach.com> |
| **Study notes** | [`my learning/`](my%20learning/) |

---

## Learning roadmap

| Stage | What gets built | What it teaches | Status |
|---|---|---|---|
| 1 | Generate, build and run the project | Modules, the three web apps, Maven/Cargo | ✅ Done |
| 2 | `Product` document type | Repository, JCR nodes, document variants, workflow | ⏳ Next |
| 3 | Product detail page | Request flow: URL → sitemap → page → component → template | |
| 4 | Product list with paging | Java components, `HstQuery`, content beans | |
| 5 | Search and filter | Queries, facets, taxonomy | |
| 6 | Editable "featured products" block | Component parameters, Experience Manager | |
| 7 | `ReviewService` Spring bean | Spring inside HST | |
| 8 | REST endpoint `/api/products` | JAX-RS in HST | |
| 9 | Headless page as JSON | Page Model API | |
| 10 | Tests, distribution, deploy | Testing and production setup | |

---

## Architecture in short

brXM consists of three parts that run together in one Tomcat:

| Part | Web app | What it does |
|---|---|---|
| **CMS** | `cms.war` | Editors write, preview and publish content |
| **Repository** | (inside the CMS) | Stores all content **and configuration** as a tree of nodes (JCR). Files locally, a database in production. |
| **Site / HST** | `site.war` | Renders pages for visitors from repository content |

Plus **Essentials** (`essentials.war`), a developer tool for adding features.

**Flow:** editor writes in the CMS → content is stored in the repository → a visitor opens a URL → the site reads the content and renders HTML.

Unlike Spring Boot, much of a brXM application is **configuration in the repository** (URLs, pages, document types), written as YAML in `repository-data` and loaded on startup. Java is used for the logic (components, beans, services).

---

## Project structure

| Module | Contents |
|---|---|
| `cms`, `cms-dependencies` | The CMS web app |
| `site/components` | **Java code**: HST components and content beans |
| `site/webapp` | The site web app (`site.war`) |
| `repository-data/application` | Configuration loaded in **every** environment |
| `repository-data/development` | Configuration for **local development only** (test users) |
| `repository-data/site` | Site configuration: sitemap, pages, components |
| `repository-data/site-development` | Sample content for local development |
| `repository-data/webfiles` | Templates (FreeMarker), CSS and JS |
| `essentials` | The Essentials developer tool |
| `conf` | Tomcat configuration used by Cargo |
| `src/main/assembly` | Distribution packaging |

---

## Running locally

From the project root:

```bash
mvn clean verify
mvn -P cargo.run -Drepo.path=./storage
```

> **PowerShell:** quote every argument that contains a dot, otherwise PowerShell splits it:
> `mvn "-Pcargo.run" "-Drepo.path=./storage"`

`-Drepo.path=./storage` keeps the repository outside `target/`, so `mvn clean` does not delete your content. The `storage/` folder is ignored by Git. To start with a fresh repository, stop the app and delete `storage/`.

| URL | Login |
|---|---|
| <http://localhost:8080/essentials> | – |
| <http://localhost:8080/cms> | `admin` / `admin` |
| <http://localhost:8080/cms/console> | `admin` / `admin` |
| <http://localhost:8080/reviews> (the site) | – |

Logs are in `target/tomcat10x/logs`.

### Without development data

By default, the `repository-data/development` module (test users and sample data) is bootstrapped. To start **without** it, for example against an existing repository:

```bash
mvn -P cargo.run,without-development-data
```

---

## Automatic export

Automatic export of repository changes to the filesystem is on by default: changes made in the CMS (for example a new document type) are written as YAML into `repository-data`.

Toggle it in the console (<http://localhost:8080/cms/console>) with **Enable/Disable Auto Export** at the top right. To change the project default, edit:

```
repository-data/application/src/main/resources/hcm-config/configuration/modules/autoexport-module.yaml
```

---

## Building distributions

```bash
mvn clean verify
mvn -P dist                          # main wars and shared libraries
mvn -P dist-with-development-data    # also includes repository-data-development
```

The tarball is written to `target/`. The `dist-with-development-data` variant is meant for development and CI environments only. To customize distributions, see `src/main/assembly/*.xml`.

If an organization uses several site projects, the distribution assembly must be configured to include all site web apps; this project is stand-alone.

---

## Running in Docker

```bash
mvn clean install
mvn -Pdocker.build     # builds image nl.learning/reviews:0.1.0-SNAPSHOT
```

| Command | Database |
|---|---|
| `mvn -Pdocker.run` | In-memory H2 |
| `mvn -Pdocker.run,docker.mysql` | Embedded MySQL (credentials `admin`/`admin`, DB name = artifactId) |
| `mvn -Pdocker.run,docker.postgres` | Embedded PostgreSQL (credentials `admin`/`admin`, DB name = artifactId) |
| `mvn -Pdocker.run,mysql` | External MySQL |
| `mvn -Pdocker.run,postgres` | External PostgreSQL |

For an external database, add these properties to `pom.xml` first:

```xml
<docker.db.host>DATABASE_HOSTNAME</docker.db.host>
<docker.db.port>DATABASE_PORT</docker.db.port>
<docker.db.schema>DATABASE_NAME</docker.db.schema>
<docker.db.username>DATABASE_USERNAME</docker.db.username>
<docker.db.password>DATABASE_PASSWORD</docker.db.password>
```

Application logs are shown in the terminal.

---

## Useful documentation

- [What is Bloomreach Content?](https://docs.content.bloomreach.com/getting-started/what-is-bloomreach-experience-manager)
- [Your First Project](https://docs.content.bloomreach.com/getting-started/your-first-project/get-started)
- [Run the Project](https://docs.content.bloomreach.com/getting-started/your-first-project/running-a-project)
- [Add Features (Essentials)](https://docs.content.bloomreach.com/getting-started/your-first-project/adding-features-to-a-project)
