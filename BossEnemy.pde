class BossEnemy extends BasicEnemy {
  ArrayList<Projectile> bossBullets;
  int shotsPerBurst;
  float bulletSpeed;
  int bossLevel;
  
  // Burst fire system
  int burstSize;
  int burstShotsFired;
  int burstDelay = 120;
  int lastBurstShotTime;
  boolean isReloading;
  int reloadStartTime;
  int reloadDuration = 2000;
  
  // Boss phases
  int phase;
  
  // Animation
  float breatheAnim = 0;
  float gunAngle = 0;
  boolean enteredScreen = false;
  float entryY;
  
  // Cigar smoke particles
  ArrayList<float[]> smokeParticles;
  
  // Identity
  String familyName;
  color accentColor;
  color hatColor;
  color hatBandColor;
  
  final String[] FAMILY_NAMES = {"MORETTI", "VALENTI", "RUSSO", "CALABRESE", "CASTELLANO"};
  
  BossEnemy(float x, float y, int bossLevel) {
    super(x, y, min(bossLevel, 2));
    this.bossLevel = bossLevel;
    
    this.w = 50 + bossLevel * 12;
    this.h = 60 + bossLevel * 14;
    this.health = 15 + bossLevel * 6;
    this.maxHealth = this.health;
    this.sizeScale = 1.5 + bossLevel * 0.35;
    this.speed = 1.2 + bossLevel * 0.25;
    this.pointValue = 500 + bossLevel * 250;
    this.moneyValue = 1000 + bossLevel * 500;
    this.deathDuration = 3000;
    
    this.burstSize = 4 + bossLevel * 2;
    this.shotsPerBurst = 2 + min(bossLevel, 5);
    this.bulletSpeed = 4.5 + bossLevel * 0.5;
    this.burstShotsFired = 0;
    this.lastBurstShotTime = 0;
    this.isReloading = false;
    this.reloadStartTime = 0;
    this.burstDelay = max(60, 120 - bossLevel * 10);
    this.reloadDuration = max(800, 1600 - bossLevel * 120);
    this.phase = 0;
    
    bossBullets = new ArrayList<Projectile>();
    smokeParticles = new ArrayList<float[]>();
    
    familyName = FAMILY_NAMES[min(bossLevel - 1, FAMILY_NAMES.length - 1)];
    if (bossLevel <= 0) familyName = FAMILY_NAMES[0];
    
    // Each boss family has a unique look
    switch (min(bossLevel, 5)) {
      case 1: // Moretti - classic don, dark red suit
        suitColor = color(50, 10, 10);
        accentColor = color(220, 190, 50);
        hatColor = color(40, 15, 15);
        hatBandColor = color(180, 40, 40);
        break;
      case 2: // Valenti - cold & calculated, dark blue suit
        suitColor = color(15, 15, 50);
        accentColor = color(140, 180, 220);
        hatColor = color(20, 20, 45);
        hatBandColor = color(80, 120, 200);
        break;
      case 3: // Russo - brute enforcer, charcoal suit
        suitColor = color(25, 25, 25);
        accentColor = color(200, 80, 80);
        hatColor = color(20, 20, 20);
        hatBandColor = color(180, 50, 50);
        break;
      case 4: // Calabrese - flashy, white suit
        suitColor = color(60, 55, 50);
        accentColor = color(255, 200, 100);
        hatColor = color(55, 50, 45);
        hatBandColor = color(220, 180, 80);
        break;
      default: // Castellano - godfather, black & gold
        suitColor = color(10, 10, 10);
        accentColor = color(255, 215, 0);
        hatColor = color(8, 8, 8);
        hatBandColor = color(200, 170, 40);
        break;
    }
    
    this.canShoot = false;
    
    entryY = y;
    pos.y = -80;
    hatStyle = 2;
  }
  
  void update() {
    if (!enteredScreen) {
      pos.y = lerp(pos.y, entryY, 0.02);
      if (abs(pos.y - entryY) < 5) {
        enteredScreen = true;
        pos.y = entryY;
      }
      return;
    }
    
    if (dying) {
      if (millis() - deathStartTime > deathDuration) {
        alive = false;
      }
      updateSmoke();
      return;
    }
    
    float hpPercent = (float) health / maxHealth;
    if (hpPercent < 0.33) phase = 2;
    else if (hpPercent < 0.66) phase = 1;
    else phase = 0;
    
    moveTimer++;
    float speedFactor = speed * 0.008;
    float circleSpeed = (0.01 + phase * 0.005) * speed;
    moveAngle += circleSpeed;
    
    float targetX = width / 2 + cos(moveAngle) * (width * 0.3);
    float targetY = height * 0.3 + sin(moveAngle * 0.7) * (height * 0.15);
    
    float lerpAmt = (0.02 + phase * 0.01) + speedFactor;
    pos.x = lerp(pos.x, targetX, lerpAmt);
    pos.y = lerp(pos.y, targetY, lerpAmt);
    
    breatheAnim += 0.05;
    
    // Burst fire with reload
    if (gamePlayer != null && gamePlayer.alive) {
      if (isReloading) {
        if (millis() - reloadStartTime > reloadDuration) {
          isReloading = false;
          burstShotsFired = 0;
        }
      } else {
        if (burstShotsFired < burstSize + phase) {
          if (millis() - lastBurstShotTime > burstDelay) {
            fireSingle();
            burstShotsFired++;
            lastBurstShotTime = millis();
          }
        } else {
          isReloading = true;
          reloadStartTime = millis();
        }
      }
    }
    
    for (int i = bossBullets.size() - 1; i >= 0; i--) {
      bossBullets.get(i).update();
      if (!bossBullets.get(i).active) bossBullets.remove(i);
    }
    
    updateSmoke();
  }
  
  void fireSingle() {
    if (gamePlayer == null) return;
    
    PVector toPlayer = PVector.sub(gamePlayer.pos, pos).normalize();
    gunAngle = toPlayer.heading();
    
    for (int i = 0; i < shotsPerBurst; i++) {
      float spread = radians(8) * (i - (shotsPerBurst - 1) / 2.0);
      float angle = gunAngle + spread;
      float bvx = cos(angle) * bulletSpeed;
      float bvy = sin(angle) * bulletSpeed;
      
      Projectile p = new Projectile(pos.x, pos.y, bvx, bvy, false);
      p.bulletColor = color(255, 50, 50);
      p.w = 8;
      p.h = 8;
      bossBullets.add(p);
    }
  }
  
  void checkBossBulletCollisions(Player player) {
    for (int i = bossBullets.size() - 1; i >= 0; i--) {
      Projectile b = bossBullets.get(i);
      if (b.collidesWith(player)) {
        player.takeDamage(1);
        b.active = false;
        bossBullets.remove(i);
      }
    }
  }
  
  void updateSmoke() {
    if (!dying && random(1) < 0.3) {
      smokeParticles.add(new float[]{pos.x + 5 * sizeScale, pos.y - h / 2 - 5, 0, random(2, 4)});
    }
    
    for (int i = smokeParticles.size() - 1; i >= 0; i--) {
      float[] p = smokeParticles.get(i);
      p[0] += random(-0.5, 0.5);
      p[1] -= 0.5;
      p[2] += 1;
      if (p[2] > 60) smokeParticles.remove(i);
    }
  }
  
  void drawCharacter() {
    for (Projectile b : bossBullets) {
      b.drawProjectile();
    }
    
    if (dying) {
      drawBossDying();
      return;
    }
    
    pushMatrix();
    translate(pos.x, pos.y);
    float breathe = sin(breatheAnim) * 1.5;
    
    noStroke();
    
    fill(0, 0, 0, 50);
    ellipse(0, h / 2 + 3, w * 1.3, 10);
    
    float s = sizeScale * 0.7;
    
    // Legs
    fill(30);
    rect(-10 * s, 8 * s, 8 * s, 16 * s);
    rect(2 * s, 8 * s, 8 * s, 16 * s);
    
    // Shoes
    fill(15);
    rect(-11 * s, 22 * s, 10 * s, 4 * s);
    rect(1 * s, 22 * s, 10 * s, 4 * s);
    fill(60, 60, 60, 100);
    rect(-9 * s, 22 * s, 4 * s, 2 * s);
    rect(3 * s, 22 * s, 4 * s, 2 * s);
    
    // Body
    fill(suitColor);
    rect(-14 * s, -12 * s + breathe, 28 * s, 22 * s);
    
    stroke(200, 170, 50, 80);
    strokeWeight(1);
    for (float i = -12 * s; i <= 12 * s; i += 4 * s) {
      line(i, -12 * s + breathe, i, 10 * s + breathe);
    }
    noStroke();
    
    // Vest
    fill(red(suitColor) + 20, green(suitColor) + 10, blue(suitColor) + 10);
    rect(-6 * s, -10 * s + breathe, 12 * s, 18 * s);
    
    // Chain using boss accent color
    stroke(accentColor);
    strokeWeight(2);
    noFill();
    arc(0, -2 * s + breathe, 10 * s, 8 * s, -PI * 0.3, PI * 0.3);
    noStroke();
    fill(accentColor);
    ellipse(0, 3 * s + breathe, 4 * s, 4 * s);
    fill(255, 220, 80);
    textSize(5 * s);
    textAlign(CENTER, CENTER);
    text("$", 0, 2.5 * s + breathe);
    
    // Shirt
    fill(180);
    rect(-3 * s, -8 * s + breathe, 6 * s, 14 * s);
    
    // Tie using accent
    fill(red(hatBandColor), green(hatBandColor), blue(hatBandColor));
    rect(-2 * s, -7 * s + breathe, 4 * s, 12 * s);
    fill(red(hatBandColor) - 30, green(hatBandColor) - 10, blue(hatBandColor) - 10);
    ellipse(0, -7 * s + breathe, 5 * s, 3 * s);
    
    // Left arm
    pushMatrix();
    fill(suitColor);
    translate(-15 * s, -8 * s + breathe);
    rect(-3 * s, 0, 6 * s, 16 * s);
    fill(190, 160, 120);
    rect(-2 * s, 15 * s, 5 * s, 4 * s);
    fill(220, 190, 50);
    rect(-1 * s, 15 * s, 2 * s, 2 * s);
    fill(200, 50, 50);
    rect(1 * s, 16 * s, 2 * s, 2 * s);
    popMatrix();
    
    // Right arm + Tommy gun
    pushMatrix();
    fill(suitColor);
    translate(15 * s, -8 * s + breathe);
    rect(-3 * s, 0, 6 * s, 14 * s);
    fill(190, 160, 120);
    rect(-2 * s, 13 * s, 5 * s, 4 * s);
    
    pushMatrix();
    translate(2 * s, 8 * s);
    rotate(gunAngle + HALF_PI);
    fill(60, 50, 40);
    rect(-2 * s, -20 * s, 4 * s, 20 * s);
    if (!isReloading && millis() - lastBurstShotTime < 80) {
      fill(255, 200, 50, 200);
      ellipse(0, -22 * s, 10 * s, 10 * s);
      fill(255, 255, 200, 150);
      ellipse(0, -22 * s, 6 * s, 6 * s);
    }
    fill(80, 65, 50);
    rect(-3 * s, -4 * s, 6 * s, 8 * s);
    fill(90, 80, 70);
    ellipse(0, 2 * s, 8 * s, 8 * s);
    fill(70, 60, 50);
    ellipse(0, 2 * s, 5 * s, 5 * s);
    fill(100, 70, 40);
    rect(-2 * s, 4 * s, 4 * s, 10 * s);
    popMatrix();
    popMatrix();
    
    // Reload indicator
    if (isReloading) {
      float reloadPct = (float)(millis() - reloadStartTime) / reloadDuration;
      fill(0, 0, 0, 120);
      rect(-15 * s, -40 * s, 30 * s, 4 * s);
      fill(255, 200, 50);
      rect(-15 * s, -40 * s, 30 * s * reloadPct, 4 * s);
      fill(255, 220, 100);
      textSize(5 * s);
      text("RELOAD", 0, -44 * s);
    }
    
    // Head
    fill(190, 160, 120);
    rect(-8 * s, -26 * s, 16 * s, 14 * s);
    fill(180, 150, 110);
    rect(-6 * s, -14 * s, 12 * s, 3 * s);
    fill(170, 140, 100);
    rect(-9 * s, -24 * s, 18 * s, 3 * s);
    
    if (phase >= 2) fill(255, 50, 50);
    else fill(0);
    rect(-6 * s, -22 * s, 4 * s, 3 * s);
    rect(2 * s, -22 * s, 4 * s, 3 * s);
    
    stroke(0);
    strokeWeight(2);
    line(-7 * s, -26 * s, -2 * s, -24 * s);
    line(7 * s, -26 * s, 2 * s, -24 * s);
    noStroke();
    
    fill(80, 30, 30);
    rect(-4 * s, -16 * s, 8 * s, 3 * s);
    fill(220, 190, 50);
    rect(1 * s, -16 * s, 2 * s, 2 * s);
    
    fill(160, 120, 60);
    rect(4 * s, -17 * s, 10 * s, 2 * s);
    fill(255, 100, 0);
    rect(13 * s, -17 * s, 2 * s, 2 * s);
    
    stroke(180, 80, 80);
    strokeWeight(2);
    line(-7 * s, -24 * s, -3 * s, -15 * s);
    noStroke();
    
    // Hat brim
    fill(hatColor);
    rect(-12 * s, -30 * s, 24 * s, 4 * s);
    // Hat top
    fill(red(hatColor) - 5, green(hatColor) - 3, blue(hatColor) - 3);
    rect(-9 * s, -38 * s, 18 * s, 9 * s);
    // Hat band
    fill(hatBandColor);
    rect(-9 * s, -31 * s, 18 * s, 2 * s);
    
    // Unique boss features
    int bl = min(bossLevel, 5);
    if (bl == 2) {
      // Valenti: monocle on right eye
      noFill();
      stroke(accentColor);
      strokeWeight(1.5);
      ellipse(4 * s, -21 * s, 6 * s, 6 * s);
      line(7 * s, -20 * s, 12 * s, -14 * s);
      noStroke();
    } else if (bl == 3) {
      // Russo: scar across left eye
      stroke(180, 60, 60);
      strokeWeight(2);
      line(-8 * s, -25 * s, -3 * s, -17 * s);
      noStroke();
    } else if (bl == 4) {
      // Calabrese: gold tooth grin visible
      fill(255, 215, 0);
      rect(-1 * s, -16 * s, 3 * s, 2 * s);
      rect(3 * s, -16 * s, 2 * s, 2 * s);
    } else if (bl >= 5) {
      // Castellano: gold crown ornament on hat
      fill(255, 215, 0);
      triangle(-3 * s, -38 * s, 0, -42 * s, 3 * s, -38 * s);
      triangle(-7 * s, -38 * s, -5 * s, -41 * s, -3 * s, -38 * s);
      triangle(3 * s, -38 * s, 5 * s, -41 * s, 7 * s, -38 * s);
    }
    
    // Family name plate
    fill(0, 0, 0, 120);
    float nameW = textWidth(familyName) + 16;
    rect(-nameW / 2, -46 * s, nameW, 10);
    fill(accentColor);
    textSize(8);
    textAlign(CENTER, CENTER);
    text(familyName, 0, -41 * s);
    
    if (phase >= 1) {
      noFill();
      stroke(255, 50, 50, 50 + phase * 30);
      strokeWeight(2 + phase);
      ellipse(0, 0, w + 10, h + 10);
      noStroke();
    }
    
    popMatrix();
    
    for (float[] p : smokeParticles) {
      fill(200, 200, 200, map(p[2], 0, 60, 100, 0));
      noStroke();
      ellipse(p[0], p[1], p[3] + p[2] * 0.1, p[3] + p[2] * 0.1);
    }
    
    drawHealthBar();
  }
  
  void drawBossDying() {
    float elapsed = millis() - deathStartTime;
    float progress = elapsed / deathDuration;
    
    pushMatrix();
    translate(pos.x, pos.y);
    
    for (int i = 0; i < 3; i++) {
      float ex = sin(elapsed * 0.005 + i * 2) * w * 0.6;
      float ey = cos(elapsed * 0.007 + i * 3) * h * 0.6;
      float eSize = random(10, 25) * (1 - progress);
      
      fill(255, 150 + random(100), 0, 255 * (1 - progress));
      noStroke();
      ellipse(ex, ey, eSize, eSize);
      fill(255, 255, 200, 200 * (1 - progress));
      ellipse(ex, ey, eSize * 0.5, eSize * 0.5);
    }
    
    float alpha = 255 * (1 - progress);
    if ((millis() / 100) % 2 == 0) fill(255, 50, 50, alpha);
    else fill(255, 200, 50, alpha);
    
    scale(sizeScale * (1 + progress * 0.3));
    rotate(progress * TWO_PI * 2);
    
    rect(-14, -20, 28, 35);
    
    popMatrix();
  }
}
