class BasicEnemy extends Character {
  float speed;
  int pointValue;
  int moneyValue;
  
  // Death animation
  boolean dying = false;
  int deathStartTime = 0;
  int deathDuration = 1000;
  
  // Movement pattern
  float moveAngle;
  float moveTimer;
  int moveChangeInterval;
  
  // Visual variation
  int suitColor;
  int hatStyle;
  float sizeScale;
  int enemyTier;
  
  // Animation
  float walkAnim = 0;
  
  // Shooting (some enemies have a pistol)
  boolean canShoot;
  ArrayList<Projectile> enemyBullets;
  int enemyFireRate;
  int lastEnemyFireTime;
  float shootRange = 300;
  
  BasicEnemy(float x, float y, int tier) {
    super(x, y, 24 + tier * 6, 36 + tier * 8, 2 + tier);
    this.enemyTier = tier;
    this.speed = 1.5 - tier * 0.2;
    this.sizeScale = 1.0 + tier * 0.25;
    this.pointValue = 100 + tier * 50;
    this.moneyValue = 200 + tier * 150;
    
    this.moveAngle = random(TWO_PI);
    this.moveTimer = 0;
    this.moveChangeInterval = (int) random(60, 150);
    
    switch (tier) {
      case 0: suitColor = color(100, 80, 70); break;
      case 1: suitColor = color(60, 60, 80); break;
      case 2: suitColor = color(40, 10, 10); break;
      default: suitColor = color(80); break;
    }
    hatStyle = tier;
    
    // Higher tier = higher chance of having a gun
    float shootChance = 0.15 + tier * 0.2;
    canShoot = random(1) < shootChance;
    if (canShoot) {
      enemyBullets = new ArrayList<Projectile>();
      enemyFireRate = 3500 - tier * 400;
      lastEnemyFireTime = millis() + (int) random(2000, 4000);
    }
  }
  
  void update() {
    if (dying) {
      if (millis() - deathStartTime > deathDuration) {
        alive = false;
      }
      return;
    }
    
    moveTimer++;
    if (moveTimer > moveChangeInterval) {
      moveAngle = random(TWO_PI);
      moveChangeInterval = (int) random(60, 150);
      moveTimer = 0;
    }
    
    if (gamePlayer != null && gamePlayer.alive) {
      PVector toPlayer = PVector.sub(gamePlayer.pos, pos);
      float targetAngle = toPlayer.heading();
      moveAngle = lerp(moveAngle, targetAngle, 0.02 + enemyTier * 0.01);
      
      // Shooting logic
      if (canShoot && toPlayer.mag() < shootRange && millis() - lastEnemyFireTime > enemyFireRate) {
        fireAtPlayer(toPlayer);
        lastEnemyFireTime = millis();
      }
    }
    
    vel.set(cos(moveAngle) * speed, sin(moveAngle) * speed);
    pos.add(vel);
    constrainToScreen();
    
    walkAnim += 0.15;
    
    // Update bullets
    if (canShoot) {
      for (int i = enemyBullets.size() - 1; i >= 0; i--) {
        enemyBullets.get(i).update();
        if (!enemyBullets.get(i).active) enemyBullets.remove(i);
      }
    }
  }
  
  void fireAtPlayer(PVector toPlayer) {
    PVector dir = toPlayer.copy().normalize();
    float bSpeed = 3.5 + enemyTier * 0.5;
    Projectile p = new Projectile(pos.x + dir.x * 15, pos.y + dir.y * 10, dir.x * bSpeed, dir.y * bSpeed, false);
    p.bulletColor = color(255, 140, 60);
    p.w = 5;
    p.h = 5;
    enemyBullets.add(p);
  }
  
  void checkEnemyBulletCollisions(Player player) {
    if (!canShoot) return;
    for (int i = enemyBullets.size() - 1; i >= 0; i--) {
      Projectile b = enemyBullets.get(i);
      if (b.collidesWith(player)) {
        player.takeDamage(1);
        b.active = false;
        enemyBullets.remove(i);
      }
    }
  }
  
  void constrainToScreen() {
    if (pos.x < w / 2) { pos.x = w / 2; moveAngle = PI - moveAngle; }
    if (pos.x > width - w / 2) { pos.x = width - w / 2; moveAngle = PI - moveAngle; }
    if (pos.y < h / 2) { pos.y = h / 2; moveAngle = -moveAngle; }
    if (pos.y > height - h / 2) { pos.y = height - h / 2; moveAngle = -moveAngle; }
  }
  
  void takeDamage(int dmg) {
    if (!dying) {
      health -= dmg;
      if (health <= 0) {
        health = 0;
        dying = true;
        deathStartTime = millis();
      }
    }
  }
  
  void drawCharacter() {
    // Draw enemy bullets first (behind character)
    if (canShoot) {
      for (Projectile b : enemyBullets) {
        b.drawProjectile();
      }
    }
    
    if (dying) {
      drawDying();
      return;
    }
    
    pushMatrix();
    translate(pos.x, pos.y);
    scale(sizeScale);
    
    float legOff = sin(walkAnim) * 3;
    noStroke();
    
    // Shadow
    fill(0, 0, 0, 35);
    ellipse(0, h / (2 * sizeScale) + 2, w / sizeScale * 1.1, 6);
    
    // Legs
    fill(50);
    rect(-6, 6 + legOff, 5, 12);
    rect(1, 6 - legOff, 5, 12);
    
    // Shoes
    fill(25);
    rect(-7, 16 + legOff, 7, 3);
    rect(0, 16 - legOff, 7, 3);
    
    // Body
    fill(suitColor);
    rect(-10, -8, 20, 16);
    
    // Shirt
    fill(200);
    rect(-2, -6, 4, 12);
    
    // Left arm
    fill(suitColor);
    rect(-13, -6, 4, 12);
    fill(200, 170, 140);
    rect(-12, 5, 3, 3);
    
    // Right arm (with or without pistol)
    if (canShoot) {
      drawArmWithPistol();
    } else {
      fill(suitColor);
      rect(9, -6, 4, 12);
      fill(200, 170, 140);
      rect(10, 5, 3, 3);
    }
    
    // Head
    fill(200, 170, 140);
    rect(-6, -19, 12, 11);
    
    // Angry eyes
    fill(0);
    rect(-4, -16, 3, 2);
    rect(2, -16, 3, 2);
    stroke(0);
    strokeWeight(1);
    line(-5, -17 - enemyTier, -2, -17);
    line(5, -17 - enemyTier, 2, -17);
    noStroke();
    
    // Mouth
    fill(100, 50, 50);
    rect(-3, -11, 6, 2);
    
    if (enemyTier >= 1) {
      fill(150, 130, 110, 80);
      rect(-5, -12, 10, 4);
    }
    
    if (enemyTier >= 2) {
      stroke(180, 100, 100);
      strokeWeight(1);
      line(3, -18, 6, -12);
      noStroke();
    }
    
    drawHat();
    
    popMatrix();
    
    drawHealthBar();
  }
  
  void drawArmWithPistol() {
    pushMatrix();
    fill(suitColor);
    translate(10, -4);
    
    // Arm pointing toward player
    float gunAngle = 0;
    if (gamePlayer != null) {
      PVector toP = PVector.sub(gamePlayer.pos, pos);
      gunAngle = constrain(toP.heading(), -0.8, 0.8);
    }
    rotate(gunAngle * 0.3);
    
    rect(-1, -2, 4, 12);
    // Hand
    fill(200, 170, 140);
    rect(0, 9, 3, 3);
    
    // Pistol
    fill(50, 45, 40);
    rect(1, 6, 8, 2);
    rect(2, 8, 2, 3);
    
    // Muzzle flash
    if (millis() - lastEnemyFireTime < 80) {
      fill(255, 180, 50, 200);
      noStroke();
      ellipse(9, 7, 6, 6);
    }
    
    popMatrix();
  }
  
  void drawHat() {
    switch (hatStyle) {
      case 0:
        fill(80, 70, 60);
        rect(-7, -23, 14, 5);
        rect(-8, -20, 16, 2);
        break;
      case 1:
        fill(40, 35, 50);
        rect(-8, -25, 16, 3);
        rect(-6, -29, 12, 5);
        break;
      case 2:
        fill(20, 10, 10);
        rect(-8, -25, 16, 3);
        rect(-5, -33, 10, 9);
        fill(80, 20, 20);
        rect(-5, -26, 10, 2);
        break;
    }
  }
  
  void drawDying() {
    float elapsed = millis() - deathStartTime;
    float progress = elapsed / deathDuration;
    
    pushMatrix();
    translate(pos.x, pos.y);
    
    if ((millis() / 80) % 2 == 0) {
      tint(255, 0, 0, 255 * (1 - progress));
      fill(255, 50, 50, 255 * (1 - progress));
    } else {
      fill(255, 255, 255, 255 * (1 - progress));
    }
    
    scale(sizeScale * (1 - progress * 0.5));
    rotate(progress * PI);
    
    rect(-10, -18, 20, 30);
    
    popMatrix();
    noTint();
  }
}
