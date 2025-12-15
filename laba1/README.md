# Lab 1: Department Information Resources System

A Haskell application for managing information resources of a department (кафедра) using type classes, instances, and MySQL database.

## Description

This application implements a complete information system for managing department resources with:
- **8 database tables** (departments, authors, resource_types, resources, network_addresses, users, resource_users, usage_statistics)
- **Type classes and instances**: Uses Haskell type classes (`Storable`, `Searchable`, `Updatable`) with instances for all entities
- **Full CRUD operations**: Create, Read, Update, Delete for all entities
- **Search functionality**: Full-text search across resources, authors, users, and other entities
- **MySQL integration**: Uses `mysql-simple` library

## Prerequisites (Mac)

1. **Install Homebrew** (if not already installed):
   ```bash
   /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
   ```

2. **Install MySQL client libraries and dependencies**:
   ```bash
   brew install mysql-client pcre openssl@3
   ```

3. **Install Docker** (for MySQL database):
   ```bash
   brew install --cask docker
   ```
   Or download from [docker.com](https://www.docker.com/products/docker-desktop)

4. **Install GHC and Cabal**:
   ```bash
   brew install ghc cabal-install
   ```

## Setup

1. **Start MySQL database**:
   ```bash
   cd lab1
   docker compose up -d
   ```

2. **Initialize database schema**:
   ```bash
   sleep 5  # Wait for MySQL to start
   docker compose exec -T mysql mysql -uroot -prootpassword < schema.sql
   ```

3. **Create cabal configuration** (if not exists):
   The `cabal.project.local` file is already configured for Mac with Homebrew paths.

## Build

```bash
cd lab1
export PATH="/opt/homebrew/opt/mysql-client/bin:$PATH"
cabal build
```

## Run

```bash
export PATH="/opt/homebrew/opt/mysql-client/bin:$PATH"
cabal run department-resources
```

## Usage

The application provides an interactive menu:
- **1-4**: Manage resources (create, list, search, update)
- **5-7**: Manage authors (create, list, search)
- **8-9**: Manage users (create, list)
- **10-11**: Manage usage statistics (create, list)
- **0**: Exit

## Database Configuration

- **Host**: localhost
- **Port**: 3306
- **Database**: department_resources
- **User**: deptuser
- **Password**: deptpass

To stop the database:
```bash
docker compose down
```

## Troubleshooting

- **Build errors**: Make sure MySQL client libraries are installed via Homebrew
- **Connection errors**: Ensure Docker is running and MySQL container is started
- **Permission errors**: Check Docker Desktop is running
