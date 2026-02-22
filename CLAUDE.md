# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

BulkyBook is an ASP.NET Core 6 MVC e-commerce application for selling books. It uses SQL Server, Entity Framework Core, Stripe for payments, and ASP.NET Identity for authentication.

## Build and Run Commands

```bash
# Build the entire solution
dotnet build BulkyBook.sln

# Run the web application
dotnet run --project BulkyBookWeb

# Add an EF Core migration (run from solution root)
dotnet ef migrations add <MigrationName> --project BulkyBook.DataAccess --startup-project BulkyBookWeb

# Apply pending migrations
dotnet ef database update --project BulkyBook.DataAccess --startup-project BulkyBookWeb
```

The SDK is pinned to 6.0.428 via `global.json`. NuGet package versions are centrally managed in `Directory.Packages.props` — add versions there and reference packages without versions in individual `.csproj` files.

## Architecture

**4-project N-tier solution with Repository + Unit of Work pattern:**

- **BulkyBookWeb** — ASP.NET Core MVC app. Uses Areas (`Admin`, `Customer`, `Identity`) for routing. Default route: `{area=Customer}/{controller=Home}/{action=Index}/{id?}`
- **BulkyBook.DataAccess** — EF Core DbContext (`ApplicationDbContext`), generic `Repository<T>`, entity-specific repositories, and `UnitOfWork` that exposes all repositories with a single `Save()` method
- **BulkyBook.Models** — Entity classes and ViewModels (in `ViewModels/` subfolder)
- **BulkyBook.Utility** — Static constants (`SD.cs` for roles, order/payment statuses), Stripe settings, email sender

## Key Patterns

**Repository access** — Controllers inject `IUnitOfWork`, never DbContext directly:
```csharp
_unitOfWork.Product.GetFirstOrDefault(u => u.Id == id, includeProperties: "Category,CoverType");
_unitOfWork.Product.Update(product);
_unitOfWork.Save();
```
The `includeProperties` parameter is a comma-separated string of navigation property names for eager loading.

**Update methods** — The generic `IRepository<T>` has no `Update()`. Entity-specific repositories (e.g., `IProductRepository`) define their own `Update()` methods that selectively set changed properties.

**Tiered pricing** — Products have 4 price fields: `ListPrice`, `Price` (qty < 50), `Price50` (50-99), `Price100` (100+). Price selection is calculated in controller logic.

**Authorization** — 4 roles defined in `SD.cs`: `Role_Admin`, `Role_Employee`, `Role_User_Indi`, `Role_User_Comp`. Admin controllers use `[Authorize(Roles = SD.Role_Admin)]`. Company users get delayed payment (no Stripe at checkout).

**Database seeding** — `DbInitializer.Initialize()` runs on startup, creating roles and a default admin user if they don't exist.

## Code Style

Configured in `.editorconfig`: PascalCase for types/properties/methods, camelCase for locals, `_camelCase` for private fields. Nullable reference types enabled. File-scoped namespaces used in model classes.
