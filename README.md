# MAFIA SHOOTOUT

A classic throwback 2D swarm shoot'em up built in [Processing](https://processing.org/). Fight your way through 20 waves of rival mob families in this 8-bit mafia-themed arcade game.

## How to Play

### Controls
- **WASD / Arrow Keys** — Move & aim (8-directional)
- **Spacebar** — Fire your tommy gun
- **Enter** — Start game / restart

### Objective
Survive all 20 waves. Defeat rival mobsters, collect their cash, and take down the Don of each crime family to claim their weapon.

## Game Flow

**Regular Waves** — Mobsters swarm from all directions. Kill them, collect the money bags and health packs they drop, and survive. Enemy health and numbers scale as you progress.

**Boss Waves** (every 4th wave) — Walk right to enter the boss's territory. Each boss is the Don of a rival crime family with unique visuals, a themed arena, and devastating tommy gun fire. Defeat the Don, pick up his weapon from the floor, then walk right to return to the streets.

**Final Wave (20)** — Two bosses at once. Good luck.

## Weapon Progression

Weapons upgrade by picking up the boss's gun after each boss fight:

| Boss | Wave | Weapon | Effect |
|------|------|--------|--------|
| Don Moretti | 4 | Dual Tommy Guns | 2 bullets per shot |
| Don Valenti | 8 | Rapid Dual Tommy | 2 bullets, faster fire rate |
| Don Russo | 12 | Triple Tommy | 3-bullet spread, rapid fire |
| Don Calabrese | 16 | The Godfather | 4-bullet spread, devastating |

## The Five Families

Each boss has a unique suit, arena, and personality:

- **Moretti** — Classic don. Red speakeasy with warm lights and whiskey bottles.
- **Valenti** — Cold and calculated. Steel-blue warehouse, monocle.
- **Russo** — Brutal enforcer. Green mansion with portraits, scar across his eye.
- **Calabrese** — Flashy high-roller. Purple neon casino, gold teeth.
- **Castellano** — The final boss. Black & gold penthouse with a city skyline view and a crown on his hat.

## Features

- 8-directional aiming and shooting
- 20 waves of escalating difficulty with scaling enemy health
- 5 unique boss fights with distinct arenas and character designs
- Room transition mechanic for boss encounters
- Collectible money bags and health packs (health stacks beyond 10)
- Boss burst-fire + reload mechanic
- Weapon upgrade system tied to boss progression
- Screen shake, muzzle flashes, particle effects, floating damage text
- Dynamic HUD with health bar, score, money, wave counter, and boss HP bars
- Player back-view sprite when aiming upward

## Running the Game

1. Download and install [Processing](https://processing.org/download)
2. Clone this repo or download the ZIP
3. Open `MafiaShootout.pde` in Processing
4. Click the **Run** button (or press `Ctrl+R` / `Cmd+R`)

## Project Structure

```
MafiaShootout/
├── MafiaShootout.pde   # Main sketch — game loop, waves, backgrounds, HUD
├── Character.pde       # Base class — position, velocity, health, collision
├── Player.pde          # Player — input, weapons, pickups, sprite rendering
├── BasicEnemy.pde      # Regular enemies — movement, tiers, optional pistol
├── BossEnemy.pde       # Boss enemies — burst fire, phases, unique designs
├── Projectile.pde      # Bullets — movement, collision, cleanup
├── Pickup.pde          # Collectibles — money, health, weapon upgrades
└── README.md
```

## Built With

- [Processing 4](https://processing.org/) (Java-based creative coding environment)

## License

This project was built as a school assignment. Feel free to fork, learn from it, or use it as a starting point for your own retro shooter.
