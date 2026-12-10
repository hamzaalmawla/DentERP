# core/

Infrastructure every feature uses: environment config, the dio API client and its token refresh
interceptor, go_router with role guards, the theme, the error-code to message mapping, the
connectivity watcher and the drift database (design section 10, build prompt P2.1). Nothing here
depends on a feature.
