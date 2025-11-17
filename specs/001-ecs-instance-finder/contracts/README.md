# Contracts for ECS Instance Finder

This feature is implemented as a shell script that interacts with AWS CLI, `aws-vault`, `fzf`, and `jq`. Therefore, there are no traditional API contracts (e.g., REST/GraphQL schemas) in the conventional sense.

The "contracts" are implicitly defined by:

1.  **AWS CLI Commands**: The specific AWS CLI commands used to list profiles, ECS clusters, services, and tasks, and to describe container instances.
2.  **AWS CLI JSON Output**: The JSON structure returned by these AWS CLI commands, which `jq` is used to parse.
3.  **fzf Input/Output**: The format of the data provided to `fzf` for interactive selection, and the format of the selected output from `fzf`.

Future changes to this script should consider the stability of AWS CLI command syntax and output formats, as well as `fzf`'s expected input.
