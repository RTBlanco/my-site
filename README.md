
# My Personal Site

Personal portfolio + CMS built with **Ruby on Rails**, modern frontend tooling, and containerized deployment.
This project powers a dynamic personal website showcasing projects, content, and embedded systems work. The main reason that i created this was actually i wanted a place to not only showcase all projects and skills but a place where i can post blogs about what im currently working on and or new things that i find interesting



## ✨ Overview

`my-site` is a full-stack Rails application designed to act as both:

* A personal website
* A project showcase
* A lightweight content platform

The app combines traditional Rails conventions with modern tooling like Vite and Docker to create a fast, production-ready developer experience.



## 🧱 Tech Stack

### Backend

* Ruby on Rails
* ActiveRecord / PostgreSQL

### Frontend

* Vite
* JavaScript / TypeScript
* React.js
* Inertia.js
* HTML + CSS

### DevOps / Infrastructure

* Docker + Dev Containers
* GitHub Actions

> The repo includes Docker configuration for development and production, a `.devcontainer`, and a Kamal deployment template.

---

## 🐳 Run with Docker

Use **Docker Compose** for local development and the **production `Dockerfile`** for a live deployment. The root `compose.yaml` is for development only; it uses development database credentials and publishes Rails and Vite on loopback.

### Development (Rails + Vite with live reload)

Start Docker Desktop (or Docker Engine with the Compose v2 plugin) and run these commands from the repository root. You don't need Ruby, Node.js, or PostgreSQL installed on your host.

```bash
docker compose up -d --build
docker compose exec rails-app bin/setup --skip-server
docker compose exec rails-app bin/dev
```

Compose starts PostgreSQL and Selenium. `bin/setup --skip-server` installs gems and npm packages and prepares the database. `bin/dev` uses Overmind to run Rails and Vite in the `rails-app` container. Open [http://localhost:3000](http://localhost:3000); Vite uses port `3036` for live reload. Your source directory is mounted in the container, so you don't need to rebuild the image for code changes.

With `make`, use `make setup` and `make dev` instead. On later sessions, use `make up` and `make dev`; rerun `make setup` when dependencies change. While `make dev` is running, you can use these commands in another terminal:

| Command | What it does |
| --- | --- |
| `make processes` | Show Rails and Vite process status |
| `make debug` / `make vite` | Attach to the Rails or Vite process |
| `make web-restart` / `make vite-restart` | Restart just Rails or Vite |
| `make console` / `make migrate` / `make test` | Run Rails commands inside Docker |

Press `Ctrl+C` in the `make dev` terminal (or run `make stop` from another terminal) to stop Rails and Vite. Run `make down` or `docker compose down` to remove the containers while keeping your database and dependency volumes. `docker compose down -v` deletes those volumes, including the development database.

### Live deployment (production Docker image)

The production `Dockerfile` builds the Vite assets into the image and serves the app through Thruster on container port `80`. The development `compose.yaml` is not used here.

Run the following from a checkout of the repo on your Docker host. For a public site, you'll also need a domain and an HTTPS reverse proxy.

1. Provision PostgreSQL. For a new deployment, use a separate database for each of the primary app, cache, queue, and cable. The databases can share a server, and the Rails database user needs permission to create and migrate tables in each. The three auxiliary URLs fall back to `DATABASE_URL` for existing single-database deployments. Use a hostname reachable from the app container; if PostgreSQL runs in another container, add `--network <network-name>` to `docker run` and use the database container's name on that network.
2. Create an untracked `.env.production` file with your connection URLs and the Rails key matching `config/credentials.yml.enc` (normally supplied as `config/master.key`). Replace the example values below. Keep the file private and never commit it.

   ```dotenv
   RAILS_MASTER_KEY=your-rails-master-key
   DATABASE_URL=postgresql://app_user:password@db.example.com/my_site_production
   CACHE_DATABASE_URL=postgresql://app_user:password@db.example.com/my_site_production_cache
   QUEUE_DATABASE_URL=postgresql://app_user:password@db.example.com/my_site_production_queue
   CABLE_DATABASE_URL=postgresql://app_user:password@db.example.com/my_site_production_cable
   ```

3. Build and start the container:

   ```bash
   docker build -t my-site:production .
   docker run -d --name my-site-production \
     --restart unless-stopped \
     --env-file .env.production \
     -p 127.0.0.1:8080:80 \
     -v my-site-production-storage:/rails/storage \
     my-site:production
   ```

   The entrypoint runs `bin/rails db:prepare` before starting the server. The named volume preserves local uploads when you replace the container. Check startup logs and the health endpoint:

   ```bash
   docker logs --tail 100 my-site-production
   curl -fsS http://localhost:8080/up
   ```

4. Put the site behind HTTPS. Point your domain's DNS records at the Docker host, allow inbound TCP ports `80` and `443`, and leave `8080` bound to loopback. For example, if [Caddy](https://caddyserver.com/) runs directly on the same host, add this to its `Caddyfile`, replace `example.com` with your domain, and reload Caddy:

   ```caddyfile
   example.com {
       reverse_proxy 127.0.0.1:8080
   }
   ```

   Verify the public endpoint with `curl -fsS https://example.com/up` (substitute your domain). If you're deploying to a new domain, also review the hard-coded URL and mailer settings in `config/environments/production.rb`.

**Deploying an update:** Check out the revision you want on the server and build the new image before stopping the old container. Back up PostgreSQL and the upload volume before deploying schema changes. Run `docker rm -f my-site-production`, then repeat the `docker run` command above with the same env file and volume and recheck `/up`. This single-container replacement has a short interruption; it does not delete the named upload volume.

**Using Kamal instead:** `config/deploy.yml` is a template, not a ready-to-run deployment. Set the SSH host, image registry and credentials, proxy domain, and target architecture. Add the database URL variables under `env.secret` and source their values in `.kamal/secrets` without committing raw credentials. Once configured, run `bin/kamal setup` for the first deployment and `bin/kamal deploy` for updates. Use Kamal's HTTPS proxy instead of the manual Caddy setup above.

---

## 🛠️ Local Development Setup (Without Docker)

Install Ruby (see `.ruby-version`), Node.js, and PostgreSQL first.

### 1️⃣ Clone Repo

```bash
git clone https://github.com/RTBlanco/my-site.git
cd my-site
```

---

### 2️⃣ Install Dependencies

```bash
bundle install
npm install
```

---

### 3️⃣ Setup Database

```bash
bin/rails db:create
bin/rails db:migrate
```

---

### 4️⃣ Run Dev Server

```bash
bin/dev
```

This will start:

* Rails server
* Vite frontend build
* Any background processes defined in `Procfile.dev`.

---

## 🐳 Dev Container (Optional)

If using VSCode Dev Containers:

1. Open repo in VSCode
2. Reopen in Container
3. Dependencies will install automatically

This provides a consistent environment for development.

## 🎨 Design Inspiration & Credits

This project’s visual foundation was originally inspired by work from [@codewithsadee](https://github.com/codewithsadee).
The initial layout and design ideas came from their open-source project, which helped me kickstart the look and feel of this site.

While the original source began as a static HTML/CSS implementation, this repository represents a complete rebuild. The application has been re-architected into a full Ruby on Rails + React stack, with new structure, features, and functionality tailored to my own workflow and goals.

I’m incredibly grateful for the inspiration and wanted to give proper credit to the original creator:

Original design & inspiration: [@codewithsadee](https://github.com/codewithsadee)

Original source: [vcard-personal-portfolio](https://github.com/codewithsadee/vcard-personal-portfolio)

If you’re learning frontend design, I highly recommend checking out their work.