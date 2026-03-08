// ==========================================
// MAFIA SHOOTOUT - 8-Bit Mob Game
// IAT 167 Assignment 3
// ==========================================

boolean[] keys = new boolean[512];

Player gamePlayer;
ArrayList<Character> enemies;
ArrayList<Pickup> pickups;

// Game state: 0 = title, 1 = playing, 2 = game over, 4 = victory
int gameState;
int score;
int totalMoney;

// Wave system
int currentWave;
int totalWaves = 20;
int enemiesPerWave;
int enemiesSpawned;
int enemiesDefeated;
boolean bossWave;

// Seamless wave transitions
boolean inWaveTransition = false;
int waveEndTime = 0;
int waveCooldown = 3000;
int waveBannerStart = 0;
int waveBannerDuration = 2500;

// Boss room transitions
boolean waitingForBossEntry = false;
boolean waitingForBossExit = false;
boolean allowRightWrap = false;

// Difficulty
float difficultyMultiplier;

// Spawning
int lastSpawnTime;
int spawnInterval;

// Effects
ArrayList<float[]> particles;
ArrayList<String[]> floatingTexts;

// Background city
float[] buildingHeights;
float[] buildingWidths;
int[] buildingColors;

// Screen shake
float shakeAmount = 0;

void setup() {
  size(800, 600);
  noSmooth();
  textAlign(CENTER, CENTER);
  
  generateCityBackground();
  particles = new ArrayList<float[]>();
  floatingTexts = new ArrayList<String[]>();
  pickups = new ArrayList<Pickup>();
  
  gameState = 0;
  resetGame();
}

void resetGame() {
  gamePlayer = new Player(100, height / 2);
  enemies = new ArrayList<Character>();
  pickups = new ArrayList<Pickup>();
  currentWave = 0;
  totalMoney = 0;
  score = 0;
  difficultyMultiplier = 1.0;
  shakeAmount = 0;
  inWaveTransition = false;
  waveBannerStart = 0;
  waitingForBossEntry = false;
  waitingForBossExit = false;
  allowRightWrap = false;
  bossWave = false;
  particles.clear();
  floatingTexts.clear();
}

void generateCityBackground() {
  buildingHeights = new float[20];
  buildingWidths = new float[20];
  buildingColors = new int[20];
  for (int i = 0; i < 20; i++) {
    buildingHeights[i] = random(100, 350);
    buildingWidths[i] = random(30, 70);
    int shade = (int) random(20, 50);
    buildingColors[i] = color(shade, shade, shade + 10);
  }
}

void draw() {
  switch (gameState) {
    case 0: drawTitleScreen(); break;
    case 1: drawGame(); break;
    case 2: drawGameOver(); break;
    case 4: drawVictory(); break;
  }
}

// ============ TITLE SCREEN ============
void drawTitleScreen() {
  drawCityBackground();
  
  fill(0, 0, 0, 180);
  rect(0, 0, width, height);
  
  float flicker = random(0.85, 1.0);
  
  fill(255, 50, 50, 255 * flicker);
  textSize(52);
  text("MAFIA SHOOTOUT", width / 2, height / 4);
  
  fill(200, 170, 50, 220 * flicker);
  textSize(20);
  text("AN 8-BIT MOB STORY", width / 2, height / 4 + 45);
  
  stroke(200, 170, 50, 150);
  strokeWeight(2);
  line(width / 2 - 120, height / 4 + 65, width / 2 + 120, height / 4 + 65);
  noStroke();
  
  fill(220);
  textSize(16);
  text("WASD / ARROW KEYS  -  Move & Aim", width / 2, height / 2 + 10);
  text("SPACEBAR  -  Fire Tommy Gun", width / 2, height / 2 + 35);
  text("Shoot in 8 directions!", width / 2, height / 2 + 60);
  
  if ((millis() / 500) % 2 == 0) {
    fill(255, 220, 50);
    textSize(22);
    text("PRESS ENTER TO START", width / 2, height * 0.78);
  }
  
  fill(120);
  textSize(11);
  text("SURVIVE THE MOB WARS  |  DEFEAT ALL 20 WAVES", width / 2, height - 40);
  
  drawTitleCharacter();
}

void drawTitleCharacter() {
  float x = width / 2;
  float y = height / 2 - 60;
  float bob = sin(millis() * 0.003) * 3;
  
  pushMatrix();
  translate(x, y + bob);
  scale(2.0);
  noStroke();
  
  fill(0, 0, 0, 60);
  ellipse(0, 22, 30, 6);
  
  fill(60);
  rect(-8, 8, 6, 14);
  rect(2, 8, 6, 14);
  
  fill(130);
  rect(-12, -10, 24, 20);
  stroke(160);
  strokeWeight(1);
  for (int i = -10; i <= 10; i += 4) line(i, -10, i, 10);
  noStroke();
  
  fill(220);
  rect(-3, -8, 6, 16);
  fill(180, 30, 30);
  rect(-1, -6, 3, 10);
  
  fill(130);
  rect(-14, -6, 5, 14);
  rect(10, -6, 5, 12);
  
  fill(80, 60, 40);
  rect(12, -2, 16, 3);
  fill(50, 40, 30);
  rect(10, 0, 6, 5);
  
  fill(210, 180, 150);
  rect(-7, -22, 14, 12);
  fill(0);
  rect(-5, -18, 3, 3);
  rect(2, -18, 3, 3);
  
  fill(80);
  rect(-10, -28, 20, 4);
  fill(70);
  rect(-7, -34, 14, 7);
  fill(130, 30, 30);
  rect(-7, -28, 14, 2);
  
  popMatrix();
}

// ============ MAIN GAME ============
void drawGame() {
  if (bossWave) {
    drawBossBackground();
  } else {
    drawCityBackground();
  }
  
  pushMatrix();
  if (shakeAmount > 0) {
    translate(random(-shakeAmount, shakeAmount), random(-shakeAmount, shakeAmount));
    shakeAmount *= 0.9;
    if (shakeAmount < 0.5) shakeAmount = 0;
  }
  
  // Allow player to walk off right edge during transitions
  allowRightWrap = waitingForBossEntry || waitingForBossExit;
  
  // Screen wrap: player walks right to enter/exit boss room
  if (gamePlayer.pos.x > width + 20) {
    if (waitingForBossEntry) {
      gamePlayer.pos.x = 20;
      waitingForBossEntry = false;
      bossWave = true;
      pickups.clear();
      startWave(currentWave);
      waveBannerStart = millis();
      addFloatingText("WAVE " + currentWave, width / 2, height / 2 - 30, color(255, 220, 50), 90);
      if (currentWave == totalWaves) {
        addFloatingText("FINAL SHOWDOWN!", width / 2, height / 2 + 10, color(255, 50, 50), 90);
      } else {
        addFloatingText("BOSS INCOMING!", width / 2, height / 2 + 10, color(255, 80, 80), 90);
      }
      shakeAmount = 10;
    } else if (waitingForBossExit) {
      gamePlayer.pos.x = 20;
      waitingForBossExit = false;
      bossWave = false;
      pickups.clear();
      
      if (currentWave >= totalWaves) {
        gameState = 4;
        popMatrix();
        return;
      }
      
      currentWave++;
      boolean nextIsBoss = (currentWave % 4 == 0 || currentWave == totalWaves);
      if (nextIsBoss) {
        waitingForBossEntry = true;
        enemiesPerWave = 0;
        enemiesSpawned = 0;
        addFloatingText("WAVE " + currentWave, width / 2, height / 2 - 30, color(255, 220, 50), 90);
        addFloatingText("WALK RIGHT TO ENTER BOSS TERRITORY  " + (char)0x2192, width / 2, height / 2 + 10, color(255, 180, 50), 120);
      } else {
        startWave(currentWave);
        waveBannerStart = millis();
        addFloatingText("WAVE " + currentWave, width / 2, height / 2 - 30, color(255, 220, 50), 90);
      }
    }
  }
  
  // Wave transition logic
  if (!waitingForBossEntry && !waitingForBossExit) {
    if (enemies.size() == 0 && enemiesSpawned >= enemiesPerWave && enemiesPerWave > 0) {
      if (bossWave) {
        // Boss fight cleared — wait for player to pick up gun and walk right
        if (!waitingForBossExit) {
          waitingForBossExit = true;
          addFloatingText("BOSS DEFEATED!", width / 2, height / 2 - 20, color(255, 50, 50), 120);
          addFloatingText("GRAB THE GUN & WALK RIGHT  " + (char)0x2192, width / 2, height / 2 + 15, color(255, 200, 50), 150);
        }
      } else {
        // Regular wave cleared — cooldown then check next wave
        if (!inWaveTransition) {
          inWaveTransition = true;
          waveEndTime = millis();
          addFloatingText("WAVE " + currentWave + " CLEAR!", width / 2, height / 2, color(255, 220, 50), 90);
        }
        
        if (millis() - waveEndTime > waveCooldown) {
          currentWave++;
          if (currentWave > totalWaves) {
            gameState = 4;
            popMatrix();
            return;
          }
          
          boolean nextIsBoss = (currentWave % 4 == 0 || currentWave == totalWaves);
          if (nextIsBoss) {
            waitingForBossEntry = true;
            inWaveTransition = false;
            enemiesPerWave = 0;
            enemiesSpawned = 0;
            addFloatingText("WAVE " + currentWave, width / 2, height / 2 - 30, color(255, 220, 50), 90);
            addFloatingText("WALK RIGHT TO ENTER BOSS TERRITORY  " + (char)0x2192, width / 2, height / 2 + 10, color(255, 180, 50), 120);
          } else {
            startWave(currentWave);
            inWaveTransition = false;
            waveBannerStart = millis();
            addFloatingText("WAVE " + currentWave, width / 2, height / 2 - 30, color(255, 220, 50), 90);
          }
        }
      }
    }
  }
  
  // Spawn enemies (only during active waves)
  boolean canSpawn = !inWaveTransition && !waitingForBossEntry && !waitingForBossExit;
  if (canSpawn && enemiesSpawned < enemiesPerWave && millis() - lastSpawnTime > spawnInterval) {
    spawnEnemy();
    lastSpawnTime = millis();
  }
  
  // Update player
  gamePlayer.update();
  gamePlayer.collectPickups();
  
  // Update pickups
  for (int i = pickups.size() - 1; i >= 0; i--) {
    pickups.get(i).update();
    if (!pickups.get(i).active) pickups.remove(i);
  }
  
  // Update enemies (polymorphism)
  for (int i = enemies.size() - 1; i >= 0; i--) {
    Character enemy = enemies.get(i);
    enemy.update();
    
    if (!enemy.alive) {
      enemies.remove(i);
      enemiesDefeated++;
      continue;
    }
    
    // Collision damage
    if (!((BasicEnemy)enemy).dying && enemy.collidesWith(gamePlayer)) {
      gamePlayer.takeDamage(1);
      shakeAmount = 5;
    }
    
    // Enemy projectile checks (polymorphic: BasicEnemy shoots single, BossEnemy shoots burst)
    if (enemy instanceof BossEnemy) {
      ((BossEnemy) enemy).checkBossBulletCollisions(gamePlayer);
    } else if (enemy instanceof BasicEnemy) {
      ((BasicEnemy) enemy).checkEnemyBulletCollisions(gamePlayer);
    }
  }
  
  // Player bullets vs enemies
  gamePlayer.checkBulletCollisions(enemies);
  score = gamePlayer.score;
  totalMoney = gamePlayer.money;
  
  updateParticles();
  updateFloatingTexts();
  
  // ---- DRAW ----
  
  // Draw pickups (below characters)
  for (Pickup p : pickups) {
    p.drawPickup();
  }
  
  // Draw enemies (polymorphism)
  for (Character enemy : enemies) {
    enemy.drawCharacter();
  }
  
  // Draw player
  gamePlayer.drawCharacter();
  
  // Draw player bullets
  for (Projectile b : gamePlayer.bullets) {
    b.drawProjectile();
  }
  
  drawParticles();
  drawFloatingTexts();
  
  // Draw transition prompts
  if (waitingForBossEntry) {
    drawRoomPrompt("WALK RIGHT TO ENTER BOSS TERRITORY", color(255, 80, 80));
  }
  if (waitingForBossExit) {
    drawRoomPrompt("GRAB GUN & WALK RIGHT TO LEAVE", color(255, 200, 50));
  }
  
  popMatrix();
  
  drawWaveBanner();
  drawHUD();
  
  if (!gamePlayer.alive) {
    gameState = 2;
  }
}

void startWave(int wave) {
  bossWave = (wave % 4 == 0 || wave == totalWaves);
  enemiesPerWave = 3 + (int)(wave * 1.3);
  if (bossWave) {
    enemiesPerWave = (wave == totalWaves) ? 2 : 1;
  }
  enemiesSpawned = 0;
  enemiesDefeated = 0;
  spawnInterval = max(500, 2000 - wave * 70);
  difficultyMultiplier = 1.0 + wave * 0.1;
  lastSpawnTime = millis();
}

void spawnEnemy() {
  float spawnX, spawnY;
  int side = (int) random(4);
  switch (side) {
    case 0: spawnX = width + 30; spawnY = random(50, height - 50); break;
    case 1: spawnX = -30; spawnY = random(50, height - 50); break;
    case 2: spawnX = random(50, width - 50); spawnY = -30; break;
    default: spawnX = random(50, width - 50); spawnY = height + 30; break;
  }
  
  if (bossWave && enemiesSpawned == 0) {
    int bossLevel = currentWave / 4;
    
    if (currentWave == totalWaves) {
      BossEnemy boss1 = new BossEnemy(width * 0.35, height * 0.25, bossLevel);
      BossEnemy boss2 = new BossEnemy(width * 0.65, height * 0.25, bossLevel);
      enemies.add(boss1);
      enemies.add(boss2);
      enemiesSpawned += 2;
    } else {
      BossEnemy boss = new BossEnemy(width / 2, height * 0.25, bossLevel);
      enemies.add(boss);
      enemiesSpawned++;
    }
    
    shakeAmount = 10;
    return;
  }
  
  int maxTier = min(2, currentWave / 4);
  int tier = (int) random(0, maxTier + 1);
  
  BasicEnemy e = new BasicEnemy(spawnX, spawnY, tier);
  e.speed *= difficultyMultiplier * 0.8;
  int bonusHP = currentWave / 4;
  e.health += bonusHP;
  e.maxHealth = e.health;
  enemies.add(e);
  enemiesSpawned++;
}

// ============ ROOM TRANSITION PROMPT ============
void drawRoomPrompt(String msg, color c) {
  float pulse = sin(millis() * 0.005) * 0.15 + 0.85;
  
  // Arrow indicator on right side of screen
  float arrowX = width - 30;
  float arrowY = height / 2;
  float bob = sin(millis() * 0.006) * 8;
  
  fill(red(c), green(c), blue(c), 180 * pulse);
  noStroke();
  triangle(arrowX + bob, arrowY, arrowX - 15 + bob, arrowY - 12, arrowX - 15 + bob, arrowY + 12);
  triangle(arrowX - 10 + bob, arrowY, arrowX - 25 + bob, arrowY - 12, arrowX - 25 + bob, arrowY + 12);
  
  // Bottom prompt bar
  fill(0, 0, 0, 160);
  rect(0, height - 80, width, 30);
  fill(red(c), green(c), blue(c), 220 * pulse);
  textSize(13);
  textAlign(CENTER, CENTER);
  text(msg, width / 2, height - 65);
}

// ============ WAVE BANNER (drawn over gameplay) ============
void drawWaveBanner() {
  float elapsed = millis() - waveBannerStart;
  if (elapsed > waveBannerDuration) return;
  
  float alpha;
  if (elapsed < 400) {
    alpha = map(elapsed, 0, 400, 0, 255);
  } else if (elapsed > waveBannerDuration - 600) {
    alpha = map(elapsed, waveBannerDuration - 600, waveBannerDuration, 255, 0);
  } else {
    alpha = 255;
  }
  
  fill(0, 0, 0, alpha * 0.7);
  rect(0, height / 2 - 40, width, 80);
  stroke(200, 170, 50, alpha * 0.6);
  strokeWeight(2);
  line(80, height / 2 - 40, width - 80, height / 2 - 40);
  line(80, height / 2 + 40, width - 80, height / 2 + 40);
  noStroke();
  
  fill(255, 220, 50, alpha);
  textSize(36);
  textAlign(CENTER, CENTER);
  text("WAVE " + currentWave, width / 2, height / 2 - 10);
  
  if (bossWave) {
    fill(255, 80, 80, alpha);
    textSize(14);
    if (currentWave == totalWaves) {
      text("THE FINAL SHOWDOWN", width / 2, height / 2 + 22);
    } else {
      text("THE DON IS HERE", width / 2, height / 2 + 22);
    }
  } else {
    fill(220, 200, 200, alpha);
    textSize(14);
    text("ELIMINATE THE MOBSTERS", width / 2, height / 2 + 22);
  }
}

// ============ GAME OVER ============
void drawGameOver() {
  drawCityBackground();
  
  fill(0, 0, 0, 200);
  rect(0, 0, width, height);
  
  fill(150, 20, 20);
  textSize(56);
  text("GAME OVER", width / 2, height / 3);
  
  fill(200, 170, 50);
  textSize(20);
  text("THE FAMILY HAS FALLEN", width / 2, height / 3 + 50);
  
  fill(200);
  textSize(16);
  text("FINAL SCORE: " + score, width / 2, height / 2 + 30);
  text("MONEY EARNED: $" + totalMoney, width / 2, height / 2 + 58);
  text("WAVES SURVIVED: " + (currentWave - 1) + " / " + totalWaves, width / 2, height / 2 + 86);
  
  if ((millis() / 500) % 2 == 0) {
    fill(255, 220, 50);
    textSize(18);
    text("PRESS ENTER TO TRY AGAIN", width / 2, height * 0.82);
  }
}

// ============ VICTORY ============
void drawVictory() {
  drawCityBackground();
  
  fill(0, 0, 0, 180);
  rect(0, 0, width, height);
  
  float flicker = random(0.9, 1.0);
  
  fill(220, 190, 50, 255 * flicker);
  textSize(50);
  text("THE DON OF DONS", width / 2, height / 4);
  
  fill(255, 255, 220);
  textSize(18);
  text("You have conquered all the rival families.", width / 2, height / 4 + 50);
  text("The city is yours.", width / 2, height / 4 + 75);
  
  pushMatrix();
  translate(width / 2, height / 2 + 20);
  fill(220, 190, 50);
  rect(-15, -10, 30, 25);
  rect(-20, -10, 40, 6);
  rect(-8, 15, 16, 8);
  rect(-14, 23, 28, 4);
  noFill();
  stroke(220, 190, 50);
  strokeWeight(3);
  arc(-17, 0, 14, 20, HALF_PI, PI + HALF_PI);
  arc(17, 0, 14, 20, -HALF_PI, HALF_PI);
  noStroke();
  fill(255, 255, 200);
  textSize(16);
  text("★", 0, 2);
  popMatrix();
  
  fill(200);
  textSize(16);
  text("FINAL SCORE: " + score, width / 2, height * 0.7);
  text("TOTAL EARNINGS: $" + totalMoney, width / 2, height * 0.7 + 30);
  
  if ((millis() / 500) % 2 == 0) {
    fill(255, 220, 50);
    textSize(18);
    text("PRESS ENTER TO PLAY AGAIN", width / 2, height * 0.85);
  }
}

// ============ HUD ============
void drawHUD() {
  noStroke();
  fill(0, 0, 0, 180);
  rect(0, 0, width, 45);
  stroke(200, 170, 50, 100);
  strokeWeight(1);
  line(0, 45, width, 45);
  noStroke();
  
  // Health bar
  float hbX = 15, hbY = 12, hbW = 150, hbH = 14;
  
  fill(40);
  rect(hbX, hbY, hbW, hbH);
  
  float hpPct = (float) gamePlayer.health / gamePlayer.maxHealth;
  if (hpPct > 0.5) fill(0, 180, 0);
  else if (hpPct > 0.25) fill(200, 180, 0);
  else fill(200, 30, 30);
  rect(hbX, hbY, hbW * hpPct, hbH);
  
  noFill();
  stroke(200, 170, 50, 150);
  strokeWeight(1);
  rect(hbX, hbY, hbW, hbH);
  noStroke();
  
  fill(255);
  textSize(10);
  textAlign(LEFT, CENTER);
  text("HP: " + gamePlayer.health + "/" + gamePlayer.maxHealth, hbX + 5, hbY + hbH / 2);
  
  // Weapon display
  String wName = gamePlayer.weaponNames[min(gamePlayer.weaponLevel, gamePlayer.weaponNames.length - 1)];
  fill(255, 220, 50, 180);
  textSize(9);
  text(wName, hbX, hbY + hbH + 8);
  
  // Score
  fill(255, 220, 50);
  textSize(14);
  textAlign(CENTER, CENTER);
  text("SCORE: " + score, width / 2, 12);
  
  // Money
  fill(100, 220, 50);
  textSize(12);
  text("$" + totalMoney, width / 2, 30);
  
  // Wave info
  fill(200);
  textSize(12);
  textAlign(RIGHT, CENTER);
  text("WAVE " + currentWave + " / " + totalWaves, width - 15, 12);
  
  int aliveEnemies = 0;
  for (Character e : enemies) {
    if (e.alive && !((BasicEnemy)e).dying) aliveEnemies++;
  }
  fill(255, 120, 120);
  text("ENEMIES: " + aliveEnemies, width - 15, 30);
  
  textAlign(CENTER, CENTER);
  
  // Boss HP bars
  int bossIndex = 0;
  for (Character e : enemies) {
    if (e instanceof BossEnemy && e.alive && !((BasicEnemy)e).dying) {
      drawBossHealthBar((BossEnemy) e, bossIndex);
      bossIndex++;
    }
  }
}

void drawBossHealthBar(BossEnemy boss, int index) {
  float barW = 300, barH = 16;
  float barX = width / 2 - barW / 2;
  float barY = height - 35 - index * 32;
  
  fill(0, 0, 0, 180);
  rect(barX - 10, barY - 8, barW + 20, barH + 16);
  
  fill(40);
  rect(barX, barY, barW, barH);
  
  float hpPct = (float) boss.health / boss.maxHealth;
  fill(200, 30, 30);
  rect(barX, barY, barW * hpPct, barH);
  
  noFill();
  stroke(200, 170, 50);
  strokeWeight(1);
  rect(barX, barY, barW, barH);
  noStroke();
  
  String label = "DON " + boss.familyName;
  fill(255, 80, 80);
  textSize(11);
  text(label + "  -  HP: " + boss.health + "/" + boss.maxHealth, width / 2, barY + barH / 2);
}

// ============ CITY BACKGROUND ============
void drawCityBackground() {
  for (int y = 0; y < height; y++) {
    float t = (float) y / height;
    stroke(lerpColor(color(10, 5, 25), color(30, 15, 40), t));
    line(0, y, width, y);
  }
  noStroke();
  
  randomSeed(42);
  for (int i = 0; i < 50; i++) {
    float sx = random(width);
    float sy = random(height * 0.4);
    float brightness = random(100, 220);
    float twinkle = sin(millis() * 0.002 + i) * 30;
    fill(brightness + twinkle);
    rect(sx, sy, 2, 2);
  }
  
  fill(240, 230, 200, 200);
  ellipse(width - 100, 80, 50, 50);
  fill(10, 5, 25);
  ellipse(width - 88, 75, 40, 40);
  
  for (int i = 0; i < buildingHeights.length; i++) {
    fill(buildingColors[i]);
    float bx = i * (width / (float) buildingHeights.length);
    float bh = buildingHeights[i];
    float bw = buildingWidths[i];
    rect(bx, height - bh, bw, bh);
    
    for (float wy = height - bh + 10; wy < height - 10; wy += 15) {
      for (float wx = bx + 5; wx < bx + bw - 5; wx += 10) {
        if (random(1) < 0.4) {
          fill(255, 220, 100, random(40, 120));
        } else {
          fill(20, 20, 30, 80);
        }
        rect(wx, wy, 5, 8);
      }
    }
  }
  
  fill(35, 30, 30);
  rect(0, height - 40, width, 40);
  
  stroke(200, 180, 50, 60);
  strokeWeight(2);
  for (int x = 0; x < width; x += 40) {
    line(x, height - 20, x + 20, height - 20);
  }
  noStroke();
  
  randomSeed(millis());
}

// ============ BOSS BACKGROUND ============
void drawBossBackground() {
  int bl = max(1, currentWave / 4);
  
  color topC, botC, ambientC, floorC, wallTint, lightC;
  int seed;
  
  switch (min(bl, 5)) {
    case 1: // Moretti - speakeasy, warm red brick
      topC = color(25, 5, 5); botC = color(15, 3, 3);
      ambientC = color(120, 20, 10, 25);
      floorC = color(50, 35, 20);
      wallTint = color(15, 0, -5);
      lightC = color(255, 200, 100);
      seed = 77;
      break;
    case 2: // Valenti - cold warehouse, steel blue
      topC = color(8, 12, 28); botC = color(4, 6, 16);
      ambientC = color(20, 50, 120, 25);
      floorC = color(40, 42, 48);
      wallTint = color(-5, 0, 15);
      lightC = color(150, 200, 255);
      seed = 88;
      break;
    case 3: // Russo - mansion, rich green
      topC = color(5, 18, 8); botC = color(3, 10, 4);
      ambientC = color(20, 80, 30, 20);
      floorC = color(55, 40, 22);
      wallTint = color(-5, 10, -5);
      lightC = color(220, 255, 180);
      seed = 99;
      break;
    case 4: // Calabrese - underground casino, purple neon
      topC = color(22, 5, 30); botC = color(12, 2, 18);
      ambientC = color(100, 20, 130, 30);
      floorC = color(30, 22, 38);
      wallTint = color(10, -5, 15);
      lightC = color(255, 150, 255);
      seed = 111;
      break;
    default: // Castellano - penthouse, black & gold
      topC = color(18, 15, 5); botC = color(10, 8, 2);
      ambientC = color(100, 80, 20, 30);
      floorC = color(45, 38, 20);
      wallTint = color(8, 5, -5);
      lightC = color(255, 230, 150);
      seed = 123;
      break;
  }
  
  // Sky/wall gradient
  for (int y = 0; y < height; y++) {
    float t = (float) y / height;
    stroke(lerpColor(topC, botC, t));
    line(0, y, width, y);
  }
  noStroke();
  
  // Wall texture
  randomSeed(seed);
  if (bl == 2) {
    // Warehouse: concrete panels
    for (int by = 0; by < height - 50; by += 40) {
      for (int bx = 0; bx < width; bx += 60) {
        float shade = random(25, 40);
        fill(shade + red(wallTint), shade + green(wallTint), shade + blue(wallTint));
        rect(bx, by, 58, 38);
        stroke(shade - 8, shade - 8, shade - 5);
        strokeWeight(1);
        rect(bx, by, 58, 38);
        noStroke();
      }
    }
    // Rivets
    fill(60, 65, 70);
    for (int bx = 0; bx < width; bx += 60) {
      ellipse(bx + 3, 3, 4, 4);
      ellipse(bx + 55, 3, 4, 4);
    }
  } else if (bl == 3) {
    // Mansion: ornate wallpaper
    for (int by = 0; by < height - 50; by += 20) {
      for (int bx = 0; bx < width; bx += 20) {
        float shade = random(20, 35);
        fill(shade - 2 + red(wallTint), shade + 5 + green(wallTint), shade - 2 + blue(wallTint));
        rect(bx, by, 20, 20);
      }
    }
    // Wainscoting
    fill(35, 50, 30);
    rect(0, height * 0.55, width, 6);
    fill(30, 45, 25);
    rect(0, height * 0.55 + 6, width, height * 0.45 - 50);
    for (int x = 0; x < width; x += 80) {
      stroke(40, 55, 35);
      strokeWeight(1);
      noFill();
      rect(x + 5, height * 0.58, 70, height * 0.3);
      noStroke();
    }
  } else if (bl == 4) {
    // Casino: dark walls with neon accents
    for (int by = 0; by < height - 50; by += 12) {
      int offset = (by / 12) % 2 == 0 ? 0 : 15;
      for (int bx = offset; bx < width; bx += 30) {
        float shade = random(18, 32);
        fill(shade + red(wallTint), shade + green(wallTint), shade + blue(wallTint));
        rect(bx, by, 28, 10);
      }
    }
    // Neon strips
    stroke(200, 50, 255, 60);
    strokeWeight(2);
    line(0, 50, width, 50);
    line(0, height - 70, width, height - 70);
    noStroke();
  } else if (bl >= 5) {
    // Penthouse: marble walls
    for (int by = 0; by < height - 50; by += 30) {
      for (int bx = 0; bx < width; bx += 40) {
        float shade = random(20, 38);
        fill(shade + 6, shade + 4, shade - 3);
        rect(bx, by, 40, 30);
        // Marble vein
        stroke(shade + 12, shade + 10, shade);
        strokeWeight(0.5);
        line(bx + random(5, 35), by, bx + random(5, 35), by + 30);
        noStroke();
      }
    }
    // Gold trim lines
    stroke(200, 170, 40, 80);
    strokeWeight(2);
    line(0, height * 0.45, width, height * 0.45);
    noStroke();
  } else {
    // Default (Moretti): brick
    for (int by = 0; by < height - 40; by += 12) {
      int offset = (by / 12) % 2 == 0 ? 0 : 15;
      for (int bx = offset; bx < width; bx += 30) {
        float shade = random(25, 45);
        fill(shade + 15 + red(wallTint), shade + green(wallTint), shade - 5 + blue(wallTint));
        rect(bx, by, 28, 10);
        stroke(20, 10, 8);
        strokeWeight(1);
        rect(bx, by, 28, 10);
        noStroke();
      }
    }
  }
  
  // Ambient glow
  noStroke();
  fill(ambientC);
  rect(0, 0, width, height);
  
  // Hanging lights with themed color
  for (int i = 0; i < 4; i++) {
    float lx = width * 0.15 + i * (width * 0.25);
    stroke(100, 90, 70);
    strokeWeight(1);
    line(lx, 0, lx, 30);
    noStroke();
    fill(40, 30, 20);
    triangle(lx - 12, 30, lx + 12, 30, lx, 20);
    fill(red(lightC), green(lightC), blue(lightC), 15);
    triangle(lx - 80, height, lx + 80, height, lx, 30);
    float flicker = random(0.8, 1.0);
    fill(red(lightC), green(lightC), blue(lightC), 120 * flicker);
    ellipse(lx, 32, 8, 8);
  }
  
  // Floor
  fill(floorC);
  rect(0, height - 60, width, 60);
  stroke(red(floorC) - 10, green(floorC) - 8, blue(floorC) - 5);
  strokeWeight(1);
  for (int x = 0; x < width; x += 50) {
    line(x, height - 60, x, height);
  }
  for (int y = height - 60; y < height; y += 20) {
    line(0, y, width, y);
  }
  noStroke();
  
  // Themed decorations
  if (bl == 1) {
    // Speakeasy: bottles, wanted poster
    fill(60, 40, 25);
    rect(width / 2 - 60, 70, 120, 6);
    for (int i = 0; i < 6; i++) {
      int bc = (int) random(3);
      switch (bc) { case 0: fill(40, 80, 40); break; case 1: fill(100, 50, 20); break; default: fill(60, 30, 60); }
      rect(width / 2 - 52 + i * 20, 50, 8, 20);
    }
    fill(200, 180, 140, 150);
    rect(width - 140, 90, 50, 65);
    fill(40); textSize(5); textAlign(CENTER, CENTER); text("WANTED", width - 115, 97);
  } else if (bl == 2) {
    // Warehouse: crates, barrels
    fill(50, 40, 25); rect(30, height - 100, 40, 40); rect(32, height - 138, 36, 38);
    fill(55, 45, 30); rect(width - 80, height - 95, 45, 35);
    fill(60, 40, 30); ellipse(width - 55, height - 80, 30, 35);
    stroke(50, 35, 25); strokeWeight(2);
    line(width - 70, height - 80, width - 40, height - 80); noStroke();
  } else if (bl == 3) {
    // Mansion: framed portraits, chandelier
    fill(80, 60, 30); rect(60, 75, 90, 70); fill(100, 70, 35); rect(64, 79, 82, 62);
    fill(50, 70, 50); rect(68, 83, 74, 54);
    fill(80, 60, 30); rect(width - 160, 80, 75, 55); fill(100, 70, 35); rect(width - 156, 84, 67, 47);
    fill(60, 50, 70); rect(width - 152, 88, 59, 39);
  } else if (bl == 4) {
    // Casino: card table, chips
    fill(10, 60, 30); ellipse(width * 0.75, height - 85, 80, 40);
    fill(5, 50, 25); ellipse(width * 0.75, height - 85, 70, 32);
    // Chips
    fill(200, 30, 30); ellipse(width * 0.75 - 15, height - 90, 8, 8);
    fill(30, 30, 200); ellipse(width * 0.75 + 10, height - 88, 8, 8);
    fill(220, 200, 50); ellipse(width * 0.75, height - 92, 8, 8);
  } else {
    // Penthouse: city view window
    fill(5, 5, 20, 180); rect(width / 2 - 80, 50, 160, 100);
    fill(30, 25, 40); rect(width / 2 - 76, 54, 152, 92);
    // Mini skyline in window
    for (int i = 0; i < 8; i++) {
      float bh = random(20, 70);
      fill(15 + random(10), 12 + random(8), 25 + random(10));
      rect(width / 2 - 74 + i * 19, 146 - bh, 17, bh);
    }
    fill(240, 230, 200, 100); ellipse(width / 2 + 50, 75, 20, 20);
    // Gold frame
    noFill(); stroke(200, 170, 40, 120); strokeWeight(2);
    rect(width / 2 - 80, 50, 160, 100); noStroke();
  }
  
  // Carpet runner with themed color
  float cr = max(0, red(ambientC) - 50);
  float cg = max(0, green(ambientC) - 50);
  float cb = max(0, blue(ambientC) - 50);
  fill(cr + 40, cg + 10, cb + 10, 80);
  rect(width / 2 - 40, height - 60, 80, 60);
  
  randomSeed(millis());
}

// ============ PARTICLES ============
void updateParticles() {
  for (int i = particles.size() - 1; i >= 0; i--) {
    float[] p = particles.get(i);
    p[0] += p[2];
    p[1] += p[3];
    p[4] -= 3;
    if (p[4] <= 0) particles.remove(i);
  }
}

void drawParticles() {
  noStroke();
  for (float[] p : particles) {
    fill(p[5], p[6], p[7], p[4]);
    rect(p[0], p[1], p[8], p[8]);
  }
}

void addParticleBurst(float x, float y, color c, int count) {
  for (int i = 0; i < count; i++) {
    float angle = random(TWO_PI);
    float spd = random(1, 4);
    float[] p = new float[]{
      x, y,
      cos(angle) * spd, sin(angle) * spd,
      255,
      red(c), green(c), blue(c),
      random(2, 5)
    };
    particles.add(p);
  }
}

// ============ FLOATING TEXT ============
void updateFloatingTexts() {
  for (int i = floatingTexts.size() - 1; i >= 0; i--) {
    String[] ft = floatingTexts.get(i);
    float y = Float.parseFloat(ft[2]) - 0.8;
    int life = Integer.parseInt(ft[4]) - 1;
    ft[2] = String.valueOf(y);
    ft[4] = String.valueOf(life);
    if (life <= 0) floatingTexts.remove(i);
  }
}

void drawFloatingTexts() {
  for (String[] ft : floatingTexts) {
    float x = Float.parseFloat(ft[1]);
    float y = Float.parseFloat(ft[2]);
    int c = Integer.parseInt(ft[3]);
    int life = Integer.parseInt(ft[4]);
    float alpha = min(255, life * 5);
    
    fill(red(c), green(c), blue(c), alpha);
    textSize(16);
    textAlign(CENTER, CENTER);
    text(ft[0], x, y);
  }
}

void addFloatingText(String txt, float x, float y, color c, int life) {
  floatingTexts.add(new String[]{txt, String.valueOf(x), String.valueOf(y), String.valueOf(c), String.valueOf(life)});
}

// ============ INPUT ============
void keyPressed() {
  if (keyCode < 512) keys[keyCode] = true;
  if (key < 512) keys[key] = true;
  
  if (key == ENTER || key == RETURN) {
    if (gameState == 0) {
      gameState = 1;
      currentWave = 1;
      startWave(1);
      waveBannerStart = millis();
    } else if (gameState == 2 || gameState == 4) {
      resetGame();
      gameState = 1;
      currentWave = 1;
      startWave(1);
      waveBannerStart = millis();
    }
  }
}

void keyReleased() {
  if (keyCode < 512) keys[keyCode] = false;
  if (key < 512) keys[key] = false;
}
