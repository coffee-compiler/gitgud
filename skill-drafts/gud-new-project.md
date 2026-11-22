create a local git repository for this.
create a gitignore file and make sure nothing is added to the repository that does not belong there before each commit. e.g. .env files should not be committed
amend commits that contained files that dont belong in the repository so they never appear in the git history when this repository is pushed to a remote repository.
commit each implementation step separate.

document important information in a separate docs folder. documentation goes in the repo as md files
link to the documentation from the readme file on the base of the project
make sure you document every step needed to set up this project in a getting started guide, e.g. what tools need to be installed, what commands do you need to run. api documentation and architecture decisions go in a separate file. feel free to add new documentation pages if none of the above documentation pages seem to fit for what you want to document
