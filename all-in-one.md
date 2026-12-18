# nomad-distro-all-in-one

This Repository tries to unite several NOMAD repositories within [nomad-hzb](https://github.com/nomad-hzb) group.
The main differences between the repositories are that 
- we're using different sets of plugins
- we configure things in the compose file differently
- we may have individuall logos
- ... something missing here? 

|Pro All-in-One|Con All-in-One|
|--------------|--------------|
|only one repo to maintain|more changes to this one repo|
|only few Maintainers needed|Working with Pull Requests and Reviews|
||formalized approach to branching, tagging and release creation|
||using of the same tagged basebaseclasses version|
||more merge conflicts because of making things more configurable|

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
- maybe add needed packages to [jupyter] in the toml file
- optionally, because this is also done by the pipeline: generate the `plugins` section from all the plugins of all variants:
    ```bash
    python3 -m venv .venv       # only at first time
    pip install tomlkit         # only at first time
    source .venv/bin/activate
    python create_plugin_list_for_tests.py
    deactivate
    ```
- update the lockfile after that (this is also done by pipeline, like before):
    ```bash
    uv lock
    ```
- define your plugin entry points in the `.env` file (no longer in `nomad.yaml`). Therefor use the `NOMAD_PLUGINS_ENTRY_POINTS_INCLUDE` variable:
    ```
    NOMAD_PLUGINS_ENTRY_POINTS_INCLUDE="[
    \"nomad_north_jupyter.north_tools:jupyter\",
    \"nomad_north_voila.north_tools:voila\",
    \"nomad_battery_space.schema_packages:hzb_bs_package\",
    \"nomad_battery_space.schema_packages:hzb_bs_assembly_package\",
    ...
    \"nomad_material_processing.solution:schema\",
    ]"
    ```

## how to add custom logos
If you wanna have costum logos for your NOMAD you can put them in the `assets` folder. Create a sub folder with the identifier of your variant and put your images there.
Their names and in some cases their dimensions have to be  the same like the files to be replaced. In the `docker-compose.yaml` file you can find the `copier` service which executes `scripts/copy-assets.sh`.
In that script you can see a list of files, which can currently be replaced in the `nomad_oasis_app` container. Another possibility is to take all the files from another variant, like `assets/battery-data-space`, and replace them in you own folder.
When you like to test it, don't forget to delete the browsers images cache, and have a look into the logs of the `copier` service
