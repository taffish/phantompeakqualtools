# GCC 12 exposes both std::hash and __gnu_cxx::hash through the two namespace
# directives in the bundled spp 1.14 sources. Qualify only the legacy GNU hash.
s/hash<string>/__gnu_cxx::hash<string>/g
