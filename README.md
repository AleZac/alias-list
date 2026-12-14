
# alias-list

A simple and colorful Bash alias viewer for Linux.

## Features

- Organized alias visualization
- Comments used as section headings
- Colored terminal output
- Search aliases by name or command
- Supports `.bashrc` and `.bash_aliases`
- No external Python dependencies

## Installation

```bash
sudo install -m 755 alias-list /usr/local/bin/alias-list
```

## Usage

```bash
alias-list
alias-list -q docker
alias-list --no-color
```

## Requirements

- Python 3
- Bash configuration files

## License

This project is licensed under the MIT License.
See the [LICENSE](LICENSE) file.
