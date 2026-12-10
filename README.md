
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

Install and start Docker Desktop (or Docker Engine with the Docker Compose v2 plugin). Run the commands below from the root of the cloned repo. You don't need to install Ruby, Node.js, or PostgreSQL on your host for Docker development.

### Development (Rails + Vite with live reload)

```bash
docker compose up -d --build
docker compose exec rails-app bin/setup --skip-server
docker compose exec rails-app bin/dev
```

Compose starts PostgreSQL and Selenium. The `rails-app` container stays idle until you run `bin/dev`; `bin/setup --skip-server` installs Ruby and JavaScript dependencies and prepares the database. Open [http://localhost:3000](http://localhost:3000). Vite uses port `3036`, and your local source changes are visible inside the container.

If you have `make`, `make setup` runs the first two commands and `make dev` starts Rails and Vite. After the first setup, use `docker compose up -d` (or `make up`) and run `bin/dev` again. Rerun setup when dependencies change.

Press `Ctrl+C` to stop Rails and Vite, then run `docker compose down` (or `make down`) to stop the containers. This keeps your database and dependency volumes. `docker compose down -v` deletes them, including the development database.

### Production (build and run the image)

The production `Dockerfile` builds the Vite assets into the image and serves the app through Thruster on container port `80`. The development `compose.yaml` is not used here.

1. Provision four PostgreSQL databases for the primary app, cache, queue, and cable. They can share a PostgreSQL server, but should have distinct database names. The app's PostgreSQL user needs permission to create and migrate tables in each. Use a host reachable from the app container (`localhost` inside the container means the app container itself). If PostgreSQL is another container, join its Docker network with `--network <network-name>` and use its service or container name in the URLs.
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
     --env-file .env.production \
     -p 127.0.0.1:8080:80 \
     -v my-site-production-storage:/rails/storage \
     my-site:production
   ```

   The entrypoint runs `bin/rails db:prepare` before starting the server. The named volume preserves local uploads when you replace the container. Check startup logs and the health endpoint:

   ```bash
   docker logs -f my-site-production
   curl -fsS http://localhost:8080/up
   ```

   The loopback port is for a local check (use another terminal for `curl` while following logs). For a public deployment, put the app behind an HTTPS-terminating reverse proxy; Rails production assumes HTTPS. To remove the app container without deleting its upload volume, run `docker rm -f my-site-production`.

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