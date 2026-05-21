# Aurora16

Aplicacion web para gestion curricular y planificacion academica de instituciones educativas tecnicas.

Permite gestionar organizaciones, programas academicos, planes curriculares, certificaciones modulares, unidades didacticas, ofertas de curso, silabos (con generacion asistida por IA) y sesiones de aprendizaje.

## Stack tecnologico

| Componente       | Tecnologia                              |
|------------------|-----------------------------------------|
| Lenguaje         | Ruby 3.4.7                              |
| Framework        | Rails 8.1                               |
| Base de datos    | PostgreSQL 18                           |
| Frontend         | Hotwire (Turbo + Stimulus), Tailwind 4  |
| Asset pipeline   | Propshaft + Importmap                   |
| Almacenamiento   | AWS S3 (ActiveStorage)                  |
| IA               | Google Gemini (via ruby_llm)            |
| Autenticacion    | Devise + OmniAuth Google OAuth2         |
| Jobs / Cache     | Solid Queue, Solid Cache, Solid Cable   |
| Server           | Puma + Thruster                         |
| Deploy           | Kamal                                   |
| Testing          | RSpec, Factory Bot                      |
| Python           | docxtpl (generacion de documentos Word) |

## Inicio rapido con Dev Container (recomendado)

El proyecto incluye una configuracion completa de [Dev Containers](https://containers.dev/) para levantar el entorno de desarrollo con un solo click.

### Prerrequisitos

- [Docker Desktop](https://www.docker.com/products/docker-desktop/) instalado y corriendo
- [VS Code](https://code.visualstudio.com/) con la extension [Dev Containers](https://marketplace.visualstudio.com/items?itemName=ms-vscode-remote.remote-containers)

### Pasos

1. **Clonar el repositorio**

   ```bash
   git clone git@github.com:wcpaez/aurora16.git
   cd aurora16
   ```

2. **Configurar variables de entorno**

   ```bash
   cp .devcontainer/.rails.env.example .devcontainer/.rails.env
   ```

   Edita `.devcontainer/.rails.env` y completa las credenciales necesarias. Consulta la seccion [Variables de entorno](#variables-de-entorno) para mas detalle.

3. **Abrir en Dev Container**

   Abre el proyecto en VS Code y ejecuta el comando:

   > **Dev Containers: Reopen in Container** (`Ctrl+Shift+P` / `Cmd+Shift+P`)

   Esto construira la imagen Docker, levantara PostgreSQL y el contenedor de desarrollo. La primera vez tarda unos minutos.

4. **Preparar la base de datos**

   Una vez dentro del contenedor, abre una terminal y ejecuta:

   ```bash
   bin/rails db:migrate
   bin/rails db:seed
   ```

5. **Iniciar el servidor**

   ```bash
   bin/dev
   ```

   La aplicacion estara disponible en [http://localhost:3000](http://localhost:3000).

### Que incluye el Dev Container

- Ruby 3.4.7 con mise como version manager
- Node 22 con Yarn 4.5.1
- PostgreSQL 18 como servicio
- Python 3 con docxtpl para generacion de documentos Word
- GitHub CLI (`gh`)
- Docker-outside-of-Docker (para Kamal deploys)
- Extensiones VS Code: Ruby LSP, Docker, Claude Code, RSpec Runner
- Puertos expuestos: 3000 (Rails) y 5432 (PostgreSQL)

## Configuracion manual (sin Dev Container)

### Prerrequisitos

- Ruby 3.4.7 (recomendado instalar via [mise](https://mise.jdx.dev/) o rbenv)
- PostgreSQL 16+
- Node 22+ con Yarn
- Python 3 con pip
- libvips (para procesamiento de imagenes)

### Instalacion

```bash
# Dependencias Ruby
bundle install

# Dependencias Python (generacion de documentos Word)
pip3 install -r requirements.txt

# Crear y preparar base de datos
bin/rails db:create
bin/rails db:migrate
bin/rails db:seed

# Iniciar servidor de desarrollo
bin/dev
```

## Variables de entorno

El Dev Container carga las variables desde `.devcontainer/.rails.env`. Usa `.devcontainer/.rails.env.example` como referencia.

| Variable                | Descripcion                                    | Requerida |
|-------------------------|------------------------------------------------|-----------|
| `POSTGRES_USER`         | Usuario de PostgreSQL                          | Si        |
| `POSTGRES_PASSWORD`     | Password de PostgreSQL                         | Si        |
| `POSTGRES_HOST`         | Host de PostgreSQL (`postgres` en devcontainer)| Si        |
| `GOOGLE_CLIENT_ID`      | Client ID de Google OAuth2                     | Si        |
| `GOOGLE_CLIENT_SECRET`  | Client Secret de Google OAuth2                 | Si        |
| `AWS_ACCESS_KEY_ID`     | Access Key de AWS para S3                      | Si        |
| `AWS_SECRET_ACCESS_KEY` | Secret Key de AWS para S3                      | Si        |
| `AWS_REGION`            | Region de AWS (ej. `us-east-2`)                | Si        |
| `AWS_S3_BUCKET`         | Nombre del bucket S3                           | Si        |
| `GEMINI_API_KEY`        | API Key de Google Gemini para generacion IA    | Si        |
| `OPENAI_API_KEY`        | API Key de OpenAI (opcional)                   | No        |

## Testing

Aurora16 usa RSpec para pruebas automatizadas.

```bash
# Ejecutar todos los tests
bundle exec rspec

# Ejecutar tests por categoria
bundle exec rspec spec/models
bundle exec rspec spec/requests

# Ejecutar un archivo especifico
bundle exec rspec spec/models/user_spec.rb
```

Para mas informacion sobre como escribir y ejecutar tests, consulta la [Guia de Testing](docs/TESTING.md).

## Roles de usuario

| Rol           | Descripcion                                                                 |
|---------------|-----------------------------------------------------------------------------|
| Admin         | Gestion completa: organizaciones, programas, usuarios, planes curriculares  |
| Coordinador   | Gestiona planes curriculares y certificaciones de su programa academico     |
| Profesor      | Crea y gestiona cursos, silabos y sesiones de aprendizaje                   |

## Deployment

La aplicacion usa [Kamal](https://kamal-deploy.org/) para deployment a produccion.

```bash
bin/kamal deploy
```

## Estructura del proyecto

```
aurora16/
├── app/
│   ├── models/          # Modelos ActiveRecord
│   ├── controllers/     # Controladores
│   ├── views/           # Vistas ERB con Turbo Frames/Streams
│   ├── javascript/      # Stimulus controllers
│   └── assets/          # Stylesheets (Tailwind)
├── config/              # Configuracion de Rails, rutas, DB
├── db/
│   ├── migrate/         # Migraciones de base de datos
│   └── seeds.rb         # Datos iniciales
├── spec/                # Tests RSpec
├── scripts/             # Scripts auxiliares (Python, etc.)
├── .devcontainer/       # Configuracion Dev Container
│   ├── Dockerfile       # Imagen de desarrollo
│   ├── compose.yaml     # Docker Compose (Rails + PostgreSQL)
│   ├── .rails.env.example  # Plantilla de variables de entorno
│   └── devcontainer.json   # Configuracion del contenedor
├── Dockerfile           # Imagen de produccion
└── requirements.txt     # Dependencias Python (docxtpl)
```
