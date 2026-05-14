# Project: Expense Tracker with Category Limits
## Status: IN PROGRESS
## Plan
1. [x] Review existing template structure
2. [x] Create expense service (nodes, edges, endpoints)
3. [x] Update main.jac to import service
4. [x] Create engaging HomePage
5. [x] Create Dashboard with category management
6. [x] Create expense components (inline in Dashboard)
7. [x] Wire routing
8. [x] Add btn-secondary style to CSS
9. [x] Fix server errors and test

## Files
- services/expenseService.sv.jac — Category/Expense nodes, CRUD endpoints, summaries
- pages/HomePage.cl.jac — Engaging landing page with hero, features, CTA (simplified)
- pages/DashboardPage.cl.jac — Full expense management with CategoryCard and ExpenseRow
- index.cl.jac — Router with HomePage, LoginPage, DashboardPage
- main.jac — Server entry point with all service imports
- styles/global.css — Added btn-secondary style

## Issues
- Removed unused LLM import from expenseService.sv.jac
- Simplified HomePage to not make server calls (was causing JSON parse errors)
- Fixed "categories.map is not a function" by adding null guards to list comprehensions

## Learnings
- Use `async def` for async functions with parameters, not `async can`
- `async can with entry` is for mount effects only
- Use `int()` instead of `round()` for float to int conversion in Jac
- Don't import unused LLM modules - they can cause server errors
- Always guard list comprehensions with truthy checks when data comes from server

## Last Action
Added null guards to prevent "map is not a function" errors when server returns errors
