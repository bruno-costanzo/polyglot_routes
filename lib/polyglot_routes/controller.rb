# frozen_string_literal: true

module PolyglotRoutes
  # Included in every controller by the Railtie.
  module Controller
    def self.included(base)
      base.around_action :polyglot_routes_with_locale
      base.helper_method :switch_locale_path if base.respond_to?(:helper_method)
    end

    # The current page in another locale: switch_locale_path(:es)
    #
    # Every locale's route has the same controller and action, so url_for would match the
    # first one drawn. The named route of the wanted locale picks the right one.
    def switch_locale_path(locale)
      name = polyglot_routes_route_name
      return url_for(request.path_parameters.merge(locale: locale.to_s, only_path: true, params: request.query_parameters)) unless name

      parameters = request.path_parameters.except(:controller, :action, :locale)
                          .merge(request.query_parameters)
      public_send("#{name}_#{locale}_path", parameters)
    end

    private

    def polyglot_routes_route_name
      current = "_#{request.path_parameters[:locale]}"
      _routes.router.recognize(request) do |route, _parameters|
        return route.name.delete_suffix(current) if route.name&.end_with?(current)
      end
      nil
    end

    def polyglot_routes_with_locale(&action)
      locale = request.path_parameters[:locale]
      locale ? I18n.with_locale(locale, &action) : yield
    end
  end
end
