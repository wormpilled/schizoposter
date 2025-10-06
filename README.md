# schizoposter

A shell script to quickly create new schizo posts in your Obsidian vault using dmenu.

## Features

-   Create new schizo posts from a dmenu prompt.
-   Choose between a "Regular Post" and a "Standalone/Evergreen" post.
-   Organize regular posts into categories.
-   Automatically opens the new post in Obsidian.

## Dependencies

-   [dmenu](https://tools.suckless.org/dmenu/)
-   [wmctrl](https://www.freedesktop.org/wiki/Software/wmctrl/)
-   `notify-send` (usually comes with a desktop environment)
-   `xdg-utils`

## Installation

1.  Make the script executable:
    ```sh
    chmod +x schizoposter.sh
    ```
2.  Place the script in a directory in your `$PATH`, for example:
    ```sh
    mkdir -p ~/.local/bin
    ln -s "$(pwd)/schizoposter.sh" ~/.local/bin/schizoposter
    ```

## Configuration

1.  Create a configuration directory:
    ```sh
    mkdir -p ~/.config/schizoposter
    ```
2.  Copy the example configuration file:
    ```sh
    cp config.sh.example ~/.config/schizoposter/config.sh
    ```
3.  Edit the configuration file with your own settings:
    ```sh
    nano ~/.config/schizoposter/config.sh
    ```
    You will need to set `VAULT_PATH` and `VAULT_NAME`. You can also customize the dmenu colors and font in this file.

## Usage

Run the script from your terminal or bind it to a keyboard shortcut in your window manager or desktop environment.

```sh
schizoposter
```
