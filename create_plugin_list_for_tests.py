import tomlkit

with open("pyproject.toml", encoding="utf-8") as file:
    toml = tomlkit.load(file)

pluginsscopes = ["common"]
pluginsscopes.extend( toml["tool"]["nomad-distribution"]["variants"] )

plugins = []
for pluginscope in pluginsscopes:
    plugins.extend(toml["project"]["optional-dependencies"][pluginscope])

# remove multiple occurences
plugins = list(dict.fromkeys(plugins))

# remove self references
plugins = [str(plugin_name) for plugin_name in plugins if not str(plugin_name).startswith("nomad-distribution[")]

tomlarray = tomlkit.array()
tomlarray.extend(plugins)
tomlarray.multiline(True)

toml["project"]["optional-dependencies"]["plugins"] = tomlarray

with open("pyproject.toml", "w", encoding="utf-8") as file:
    tomlkit.dump(toml, file)