# nomad-distro-all-in-one

TODO: rewrite copier service to use logos and images for specific variants

This Repository tries to unite several NOMAD repositories within [nomad-hzb](https://github.com/nomad-hzb) group.
The main differences between the repositories are that 
- we're using different sets of plugins
- we configure things in the compose file differently
- we may have individuall logos
- ... something missing here? 

## additional parameters in .env file
This Repo uses a few more environment variables. Therefore Fairmats `generate-env.sh` was enriched a bit.
First it askes you to specify a variant identifier. Use this identifier also in the later steps (`pyproject.toml`).

## how to add your NOMAD variant to this repo

in `pyproject.toml`:
- add a variant identifier in `[tool.nomad-distribution].variants` like it is done here for `battery-data-space`:
    ```toml
    [tool.nomad-distribution]
    variants = ["battery-data-space"]
    ```
    Use the same identifier you specified while generating the `.env` file.
- under `[project.optional-dependencies]` create an array with the name of your identifier, and add your plugins to that.
    ```toml
    battery-data-space = [
    "nomad-distribution[common]",
    "nomad-baseclasses @ git+https://github.com/nomad-hzb/nomad-baseclasses.git@v1.0.1",
    "nomad-schema-plugin-run>=1.0.5",
    ...
    ]
    ```
- optionally, because this is also done by the pipeline: generate the `plugins` section from all the plugins of all variants:
    ```bash
    python3 -m venv .venv       # only at first time
    pip install tomlkit         # only at first time
    source .venv/bin/activate
    python create_plugin_list_for_tests.py
    deactivate
    ```
- update the lockfile after that (this is also done by pipeline, like everytime):
    ```bash
    uv lock
    ```


