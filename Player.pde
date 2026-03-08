class Player extends Character {
  ArrayList<Projectile> bullets;
  int fireRate = 200;
  int lastFireTime;
  int score;
  int money;
  float speed = 4;
  
  PVector aimDir;
  
  float legAnim = 0;
  float armAnim = 0;
  int facingDir = 1;
  boolean isMoving = false;
  int hitFlashEnd = 0;
  
  // Weapon upgrade system — each level from a boss kill
  int weaponLevel = 0;
  int weaponUpgradeFlashEnd = 0;
  String[] weaponNames = {
    "TOMMY GUN",           // 0: 1 bullet
    "DUAL TOMMY GUNS",     // 1: 2 bullets (boss 1)
    "RAPID DUAL TOMMY",    // 2: 2 bullets, faster (boss 2)
    "TRIPLE TOMMY",        // 3: 3 bullets, rapid (boss 3)
    "THE GODFATHER"        // 4: 4 bullets, devastating (boss 4)
  };
  
  Player(float x, float y) {
    super(x, y, 28, 40, 10);
    bullets = new ArrayList<Projectile>();
    lastFireTime = 0;
    score = 0;
    money = 0;
    collisionCooldown = 800;
    aimDir = new PVector(1, 0);
  }
  
  void constrainToScreen() {
    if (allowRightWrap) {
      pos.x = constrain(pos.x, w / 2, width + 50);
    } else {
      pos.x = constrain(pos.x, w / 2, width - w / 2);
    }
    pos.y = constrain(pos.y, h / 2, height - h / 2);
  }
  
  int getFireRate() {
    switch(weaponLevel) {
      case 0: return 230;
      case 1: return 200;
      case 2: return 150;
      case 3: return 150;
      default: return 120;
    }
  }
  
  int getBulletsPerShot() {
    switch(weaponLevel) {
      case 0: return 1;
      case 1: return 2;
      case 2: return 2;
      case 3: return 3;
      default: return 4;
    }
  }
  
  float getSpreadAngle() {
    switch(weaponLevel) {
      case 0: return 0;
      case 1: return radians(4);
      case 2: return radians(4);
      case 3: return radians(6);
      default: return radians(8);
    }
  }
  
  float getBulletSpeed() {
    switch(weaponLevel) {
      case 0: return 8;
      case 1: return 8.5;
      case 2: return 9;
      case 3: return 9;
      default: return 10;
    }
  }
  
  void upgradeWeapon() {
    weaponLevel = min(weaponLevel + 1, weaponNames.length - 1);
    weaponUpgradeFlashEnd = millis() + 2000;
    String name = weaponNames[min(weaponLevel, weaponNames.length - 1)];
    addFloatingText("WEAPON: " + name, pos.x, pos.y - 40, color(255, 220, 50), 90);
  }
  
  void update() {
    vel.set(0, 0);
    isMoving = false;
    
    float dx = 0, dy = 0;
    if (keys['w'] || keys['W'] || keys[UP]) { dy = -1; isMoving = true; }
    if (keys['s'] || keys['S'] || keys[DOWN]) { dy = 1; isMoving = true; }
    if (keys['a'] || keys['A'] || keys[LEFT]) { dx = -1; isMoving = true; facingDir = -1; }
    if (keys['d'] || keys['D'] || keys[RIGHT]) { dx = 1; isMoving = true; facingDir = 1; }
    
    if (isMoving) {
      vel.set(dx, dy);
      vel.normalize().mult(speed);
      aimDir.set(dx, dy);
      aimDir.normalize();
    }
    
    super.update();
    
    if (isMoving) {
      legAnim += 0.2;
      armAnim += 0.15;
    } else {
      legAnim *= 0.8;
      armAnim *= 0.8;
    }
    
    if (keys[' '] && millis() - lastFireTime > getFireRate()) {
      fire();
      lastFireTime = millis();
    }
    
    for (int i = bullets.size() - 1; i >= 0; i--) {
      bullets.get(i).update();
      if (!bullets.get(i).active) bullets.remove(i);
    }
  }
  
  void fire() {
    float bSpd = getBulletSpeed();
    int numBullets = getBulletsPerShot();
    float spread = getSpreadAngle();
    float baseAngle = aimDir.heading();
    
    for (int i = 0; i < numBullets; i++) {
      float offsetAngle;
      if (numBullets == 1) {
        offsetAngle = 0;
      } else {
        offsetAngle = spread * (i - (numBullets - 1) / 2.0);
      }
      float angle = baseAngle + offsetAngle;
      float bvx = cos(angle) * bSpd;
      float bvy = sin(angle) * bSpd;
      float spawnOffX = cos(angle) * 18;
      float spawnOffY = sin(angle) * 12;
      bullets.add(new Projectile(pos.x + spawnOffX, pos.y + spawnOffY - 4, bvx, bvy, true));
    }
  }
  
  void checkBulletCollisions(ArrayList<Character> enemies) {
    for (int i = bullets.size() - 1; i >= 0; i--) {
      Projectile b = bullets.get(i);
      for (int j = enemies.size() - 1; j >= 0; j--) {
        Character enemy = enemies.get(j);
        if (enemy instanceof BasicEnemy && ((BasicEnemy)enemy).dying) continue;
        if (enemy.alive && b.collidesWith(enemy)) {
          b.active = false;
          int hpBefore = enemy.health;
          enemy.takeDamage(1);
          if (hpBefore > 0 && enemy.health <= 0) {
            score += ((BasicEnemy)enemy).pointValue;
            spawnPickups((BasicEnemy) enemy);
          }
          break;
        }
      }
      if (!b.active) bullets.remove(i);
    }
  }
  
  void spawnPickups(BasicEnemy enemy) {
    int moneyVal = enemy.moneyValue;
    int numBags = 1 + (int)(moneyVal / 300);
    for (int i = 0; i < numBags; i++) {
      float ox = random(-20, 20);
      float oy = random(-15, 15);
      pickups.add(new Pickup(enemy.pos.x + ox, enemy.pos.y + oy, 0, moneyVal / numBags));
    }
    
    float healthChance = (enemy instanceof BossEnemy) ? 0.6 : 0.25;
    if (random(1) < healthChance) {
      int healAmt = (enemy instanceof BossEnemy) ? 3 : 1;
      pickups.add(new Pickup(enemy.pos.x + random(-10, 10), enemy.pos.y + random(-10, 10), 1, healAmt));
    }
    
    if (enemy instanceof BossEnemy) {
      // Extra health
      pickups.add(new Pickup(enemy.pos.x + random(-15, 15), enemy.pos.y, 1, 2));
      // Weapon upgrade drop — value encodes target weapon level
      int bl = ((BossEnemy)enemy).bossLevel;
      int targetLevel;
      switch(bl) {
        case 1: targetLevel = 1; break;  // Dual Tommy Guns
        case 2: targetLevel = 2; break;  // Rapid Dual Tommy
        case 3: targetLevel = 3; break;  // Triple Tommy
        case 4: targetLevel = 4; break;  // The Godfather
        default: targetLevel = 4; break; // Already maxed
      }
      pickups.add(new Pickup(enemy.pos.x, enemy.pos.y + 5, 2, targetLevel));
    }
  }
  
  void collectPickups() {
    for (int i = pickups.size() - 1; i >= 0; i--) {
      Pickup p = pickups.get(i);
      if (!p.active) { pickups.remove(i); continue; }
      if (p.collidesWithPlayer(this)) {
        if (p.type == 0) {
          money += p.value;
        } else if (p.type == 1) {
          health += p.value;
          if (health > maxHealth) maxHealth = health;
        } else if (p.type == 2) {
          if (p.value > weaponLevel) {
            weaponLevel = p.value;
            weaponUpgradeFlashEnd = millis() + 2000;
            String name = weaponNames[min(weaponLevel, weaponNames.length - 1)];
            addFloatingText("WEAPON: " + name, pos.x, pos.y - 40, color(255, 220, 50), 90);
          }
        }
        p.active = false;
        pickups.remove(i);
      }
    }
  }
  
  void takeDamage(int dmg) {
    if (millis() - lastCollisionTime > collisionCooldown) {
      health -= dmg;
      lastCollisionTime = millis();
      hitFlashEnd = millis() + 300;
      if (health <= 0) {
        health = 0;
        alive = false;
      }
    }
  }
  
  void drawCharacter() {
    pushMatrix();
    translate(pos.x, pos.y);
    
    boolean flashing = millis() < hitFlashEnd && (millis() / 60) % 2 == 0;
    if (flashing) tint(255, 100, 100);
    
    boolean upgradeGlow = millis() < weaponUpgradeFlashEnd;
    
    float legOffset = sin(legAnim) * 3;
    float aimAngle = aimDir.heading();
    boolean facingUp = aimDir.y < -0.4;
    
    noStroke();
    
    // Upgrade glow
    if (upgradeGlow) {
      fill(255, 220, 50, 30 + sin(millis() * 0.01) * 20);
      ellipse(0, 0, 60, 60);
    }
    
    // Shadow
    fill(0, 0, 0, 40);
    ellipse(0, h / 2 + 2, w * 1.1, 8);
    
    // Legs
    fill(60);
    rect(-8, 8 + legOffset, 6, 14);
    rect(2, 8 - legOffset, 6, 14);
    
    // Shoes
    fill(30);
    rect(-9, 20 + legOffset, 8, 4);
    rect(1, 20 - legOffset, 8, 4);
    
    // Body (suit with stripes)
    fill(130);
    rect(-12, -10, 24, 20);
    stroke(160);
    strokeWeight(1);
    for (int i = -10; i <= 10; i += 4) {
      line(i, -10, i, 10);
    }
    noStroke();
    
    if (!facingUp) {
      // Front view: shirt and tie visible
      fill(220);
      rect(-3, -8, 6, 16);
      fill(180, 30, 30);
      rect(-1, -6, 3, 10);
    } else {
      // Back view: suit back seam
      stroke(110);
      strokeWeight(1);
      line(0, -10, 0, 10);
      noStroke();
    }
    
    boolean aimingLeft = abs(aimAngle) > HALF_PI;
    
    if (facingUp) {
      // When facing up, draw gun arms behind the body first, then body is already drawn
      // Both arms go behind head but in front of body — draw them now before the head
      if (weaponLevel >= 1) {
        drawGunArm(-8, -4, aimAngle, true);
      } else {
        pushMatrix();
        fill(130);
        translate(-14, -6);
        rotate(sin(armAnim) * 0.15);
        rect(-2, 0, 5, 14);
        fill(210, 180, 150);
        rect(-1, 13, 4, 4);
        popMatrix();
      }
      drawGunArm(8, -4, aimAngle, false);
    } else if (aimingLeft) {
      drawGunArm(8, -4, aimAngle, false);
      if (weaponLevel >= 1) {
        drawGunArm(-8, -4, aimAngle, true);
      } else {
        pushMatrix();
        fill(130);
        translate(-14, -6);
        rotate(sin(armAnim) * 0.15);
        rect(-2, 0, 5, 14);
        fill(210, 180, 150);
        rect(-1, 13, 4, 4);
        popMatrix();
      }
    } else {
      if (weaponLevel >= 1) {
        drawGunArm(-8, -4, aimAngle, true);
      } else {
        pushMatrix();
        fill(130);
        translate(-14, -6);
        rotate(sin(armAnim) * 0.15);
        rect(-2, 0, 5, 14);
        fill(210, 180, 150);
        rect(-1, 13, 4, 4);
        popMatrix();
      }
      drawGunArm(8, -4, aimAngle, false);
    }
    
    if (facingUp) {
      // Back of head — no face, just hair/skin from behind
      fill(170, 130, 100);
      rect(-7, -22, 14, 12);
      // Hair on back of head
      fill(50, 30, 15);
      rect(-7, -22, 14, 5);
      rect(-6, -17, 2, 3);
      rect(4, -17, 2, 3);
    } else {
      // Front of head with face
      fill(210, 180, 150);
      rect(-7, -22, 14, 12);
      
      float eyeShiftX = constrain(aimDir.x * 2, -2, 2);
      float eyeShiftY = constrain(aimDir.y * 1, -1, 1);
      fill(0);
      rect(-5 + eyeShiftX, -18 + eyeShiftY, 3, 3);
      rect(2 + eyeShiftX, -18 + eyeShiftY, 3, 3);
      
      fill(160, 100, 100);
      rect(-3, -13, 6, 2);
    }
    
    // Fedora (same from front and back)
    fill(80);
    rect(-10, -28, 20, 4);
    fill(70);
    rect(-7, -34, 14, 7);
    fill(130, 30, 30);
    rect(-7, -28, 14, 2);
    
    popMatrix();
    
    if (flashing) noTint();
    
    drawHealthBar();
    
    if (upgradeGlow) {
      String name = weaponNames[min(weaponLevel, weaponNames.length - 1)];
      fill(255, 220, 50, 200);
      textSize(10);
      textAlign(CENTER, CENTER);
      text(name, pos.x, pos.y + h / 2 + 14);
    }
  }
  
  void drawGunArm(float armX, float armY, float aimAngle, boolean isLeft) {
    pushMatrix();
    translate(armX, armY);
    
    // Rotate to aim direction
    rotate(aimAngle);
    
    // Flip vertically when aiming into left half to prevent upside-down gun
    boolean flipped = abs(aimAngle) > HALF_PI;
    if (flipped) scale(1, -1);
    
    noStroke();
    
    // Arm extending horizontally in +X (aim direction after rotation)
    fill(130);
    rect(0, -2, 11, 4);
    // Hand
    fill(210, 180, 150);
    rect(10, -2, 4, 4);
    
    // Tommy gun extending beyond the hand
    if (weaponLevel >= 3) {
      // Shotgun tommy - double barrel
      fill(70, 55, 35);
      rect(10, -4, 18, 3);
      fill(60, 50, 35);
      rect(10, 1, 18, 3);
      // Gun body
      fill(50, 40, 30);
      rect(7, -2, 7, 6);
      // Drum mag (underneath)
      fill(90, 70, 50);
      ellipse(12, 6, 6, 6);
      fill(70, 60, 45);
      ellipse(12, 6, 4, 4);
    } else {
      // Standard tommy gun - horizontal barrel
      fill(80, 60, 40);
      rect(10, -3, 16, 3);
      // Gun body
      fill(50, 40, 30);
      rect(7, -1, 7, 5);
      // Grip
      fill(60, 50, 35);
      rect(10, 4, 2, 4);
      // Drum mag
      fill(70);
      ellipse(12, 5, 5, 5);
    }
    
    // Muzzle flash
    if (millis() - lastFireTime < 60) {
      fill(255, 200, 50, 180);
      ellipse(28, -1, 8, 8);
      fill(255, 255, 200, 120);
      ellipse(28, -1, 4, 4);
    }
    
    // Gold trim for The Godfather
    if (weaponLevel >= 4) {
      stroke(220, 190, 50, 150);
      strokeWeight(1);
      line(10, -3, 26, -3);
      noStroke();
    }
    
    popMatrix();
  }
}
