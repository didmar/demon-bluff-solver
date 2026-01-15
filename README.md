# Demon Bluff Solver

Prolog solver for [Demon Bluff](https://uzabiart.itch.io/demon-bluff), a solo game inspired by the Werewolf / Mafia social game.

## Why?

This is just a quick experiment I made to test out how well LLMs could help with writing Prolog code, given a clear explanation of the game rules in natural language (see below).
First draft was made by Claude 3 Opus, if I recall correctly, and then I manually debugged and corrected stuff.

Note that this is only partially working - some tests on actual game setups are not passing - and not all roles are implemented.

## Game explanation


The goal of the game is to find all **Evil** characters and kill them, without killing **Good** people by mistake (if you kill more than 2 Good people, you lose the game).
You give the program all the known information about the state of the game, and it outputs what can be deduced about the true identities of the characters.

- During the game, each **character** is laid out around a circle and numbered from 1 to N (where N is determined for each game). So for example, the character 1 is **adjacent** to N (counter-clockwise) and to 2 (clockwise).
- When the game starts, each character is **hidden** (card face down) and the player decides the order in which to reveal them (or can choose to not reveal some of them at all).
- There are various types of characters, and the number of characters for each type is known in advance.
- Each **character type** has a **category** that can be Villager / Outcast / Minion / Demon, and an **alignment** that can be Good / Evil (Villagers and Outcasts are Good, Minions and Demons are Evil).
- Each character type will have something that they say (a **statement**), which will be true is they are Good, but might be false is they are Evil.
- In some case what they say will depend on other cards selected by the player: for example, the judge says whether a particular character (designated by the player) is lying or not. The player can trigger their ability only once, and before that they don't say anything.
- Since Evil characters can lie, they will be presenting themselves as a Good character of some type. Therefore, we must distinguish the apparent character type (what a character says they are) from the true character type (what a character truly is)

Character types:

- Lover (Villager): says how many characters adjacent to her are evil (e.g. 0, 1 or 2)
- Judge (Villager): pick 1 character, says whether this character is lying or not
- Enlightened (Villager): says whether the closest Evil character is clockwise, counter-wise or equidistant relative to her
- Empress (Villager): pick 3 characters, says whether one of them is Evil or not
- Oracle (Villager): says the number of two characters, such that one of them is a specific Minion
- Confessor (Villager): says something like "I'm Good" or "I'm Evil", and can never lie even if actually Evil
- Minion (Evil): says a lie or a bluff (based on the type they pretend to be)
- Knight (Villager): says she can't die

Other character types not implemented yet:

- Scout (Villager): says how far is a specific Evil from another evil
- Jester (Villager): pick 4 characters, says how many of them are Evil
- Architect (Villager): says one character who is adjacent to an Evil

Check out [this wiki](https://demonbluff.wiki.gg/) for reference.

# Setup

## Docker-based setup (recommended)

Build the image:
```bash
docker build -t demon-bluff-solver .
```

Run the solver on the game state described inside `solver.pl`:
```bash
docker run -it demon-bluff-solver
```

Run the tests:
```bash
docker run demon-bluff-solver swipl -t run_tests -t halt test_solver.pl
```

## Local setup

Install [SWI-Prolog](https://www.swi-prolog.org/download/stable) and the plunit library for testing.
On Ubuntu Linux:
```bash
sudo apt install swi-prolog swi-prolog-test
```

To run the tests:
```bash
swipl -t run_tests -t halt test_solver.pl
```

