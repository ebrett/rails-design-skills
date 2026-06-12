# rails-design-system
#
# Reference-page controller. The skill substitutes __CONTROLLER__ for the class
# name derived from the chosen route (e.g. /admin/design-system =>
# Admin::DesignSystemController) and places this file at the matching path.
#
# If your app has an admin base controller (auth, layout), inherit from it
# instead of ApplicationController. The skill matches your existing convention.
class __CONTROLLER__ < ApplicationController
  def show
    # The page is static — it documents the design system. No data needed.
    # Rendered by app/views/<path>/design_system/show.html.erb.
  end
end
