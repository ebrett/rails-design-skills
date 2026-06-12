# Route registration snippets

Add the route inside `config/routes.rb`, wrapped in markers so re-runs are idempotent. Pick the form matching the chosen `routePath`.

## `/admin/design-system` (default — namespaced)

If an `admin` namespace already exists, add the line inside it. Otherwise create the namespace.

```ruby
# rails-design-system:start
namespace :admin do
  get "design-system", to: "design_system#show", as: :design_system
end
# rails-design-system:end
```

→ controller `Admin::DesignSystemController`, view `app/views/admin/design_system/show.html.erb`, URL helper `admin_design_system_path`.

## `/design-system` (flat, no namespace)

```ruby
# rails-design-system:start
get "design-system", to: "design_system#show", as: :design_system
# rails-design-system:end
```

→ controller `DesignSystemController`, view `app/views/design_system/show.html.erb`, helper `design_system_path`.

## `/styleguide`

```ruby
# rails-design-system:start
get "styleguide", to: "styleguide#show", as: :styleguide
# rails-design-system:end
```

→ controller `StyleguideController`, view `app/views/styleguide/show.html.erb`.

## Notes

- If the default `/admin` namespace is protected by an admin base controller (e.g. `Admin::BaseController` with auth), inherit the generated controller from it so the page sits behind the same auth. The skill detects this and adjusts the controller's superclass.
- Custom path: convert the path to a controller + action the standard Rails way (`/foo/bar` → `Foo::BarController#show` if namespaced, else `FooBarController`). Keep `as: :design_system` for a stable URL helper.
