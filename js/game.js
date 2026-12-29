import { MAP, WALK_BOUNDS, PLAYER_FOOT_OFFSET_Y, LAMP_BASE_COLLISION_SIZE, blocked, segmentIntersectsBuilding, buildingExit, randomBuildingExit, randomOffscreenPoint } from './world.js';

const WEAPONS = [
  { name: 'Puños', kind: 'melee', cost: 8, range: 43, damage: 1, rate: .34 },
  { name: 'Navaja', kind: 'melee', cost: 8, range: 65, damage: 2, rate: .38 },
  { name: 'Pistola', kind: 'ranged', cost: 17, range: 340, damage: 2, rate: .52, ammo: 0 },
  { name: 'Escopeta', kind: 'ranged', range: 195, damage: 1, rate: .9, ammo: 0, projectileSpeed: 500, pellets: 5, spread: .56 },
  { name: 'Bazuca', kind: 'ranged', range: 520, damage: 9, rate: 1.05, ammo: 0, projectileSpeed: 420, explosionRadius: 58 },
  { name: 'Granadas', kind: 'throwable', range: 300, damage: 8, rate: .75, ammo: 0, projectileSpeed: 360, explosionRadius: 140, fuse: .8 },
  { name: 'Ametralladora', kind: 'ranged', range: 420, damage: 2, rate: .105, ammo: 0, projectileSpeed: 610 },
  { name: 'Rayo láser', kind: 'ranged', range: 900, damage: 2, rate: .3, ammo: 0, projectileSpeed: 780 },
  { name: 'Lanzallamas', kind: 'ranged', range: 155, damage: 1, rate: .1, ammo: 0 }
];
export const KID_POINTS = 50;
const POLICE_RANKS = [
  { id: 'officer', label: 'Policía', minScore: 0, hp: 3, speed: 58, points: 250, weaponIndex: 2, uniform: '#384c5d', fireRate: 1.45, shotSpeed: 255, shotDamage: 1, contactDamage: 0, weight: 2.4 },
  { id: 'soldier', label: 'Soldado', minScore: 1500, hp: 6, speed: 74, points: 600, weaponIndex: 3, uniform: '#4c5140', fireRate: 1.05, shotSpeed: 300, shotDamage: 1, contactDamage: 1, weight: 1.7 },
  { id: 'patrol', label: 'Patrulla', minScore: 4000, hp: 8, speed: 92, points: 1300, weaponIndex: 2, vehicleType: 'patrol', fireRate: 1.2, shotSpeed: 300, shotDamage: 1, contactDamage: 1, weight: 1.4 },
  { id: 'van', label: 'Camioneta', minScore: 7000, hp: 11, speed: 108, points: 2200, weaponIndex: 6, vehicleType: 'van', fireRate: .32, shotSpeed: 370, shotDamage: 1, contactDamage: 1, weight: 1.2 },
  { id: 'tank', label: 'Tanque', minScore: 11000, hp: 18, speed: 82, points: 4200, weaponIndex: 4, vehicleType: 'tank', fireRate: 1.65, shotSpeed: 370, shotDamage: 2, contactDamage: 2, weight: 1 },
  { id: 'helicopter', label: 'Helicóptero', minScore: 16000, hp: 16, speed: 96, points: 7000, weaponIndex: 6, vehicleType: 'helicopter', airborne: true, fireRate: .24, shotSpeed: 410, shotDamage: 1, contactDamage: 1, weight: .8 },
  { id: 'exosuit', label: 'Soldado exotraje', minScore: 24000, hp: 22, speed: 74, points: 9000, weaponIndex: 8, vehicleType: 'exosuit', fireRate: 1.25, shotSpeed: 270, shotDamage: 1, contactDamage: 2, weight: .6 },
  { id: 'mech', label: 'Robot', minScore: 35000, hp: 34, speed: 62, points: 14000, weaponIndex: null, vehicleType: 'mech', fireRate: 2.1, shotSpeed: 780, shotDamage: 2, contactDamage: 2, weight: .4 }
];
const SPECIAL_ENEMY_RANKS = [
  { id: 'ufo', kind: 'alien', label: 'OVNI', minScore: 50000, hp: 30, speed: 250, points: 20000, weaponIndex: null, vehicleType: 'ufo', airborne: true, fireRate: 5, shotDamage: 2, contactDamage: 1 },
  { id: 'specter', kind: 'specter', label: 'Espectro', minScore: 70000, hp: 1, speed: 34, points: 0, weaponIndex: null, vehicleType: 'specter', intangible: true, contactDamage: 1, weight: .2 }
];
export const ENEMY_RANKS = [...POLICE_RANKS, ...SPECIAL_ENEMY_RANKS];
const ALL_ENEMY_RANKS = ENEMY_RANKS;
const TEST_ENEMIES = [{ id: 'kid', label: 'Niño disfrazado' }, ...ALL_ENEMY_RANKS.map(({ id, label }) => ({ id, label }))];
const CANDY_BOOST_DURATION = 14;
const BOOST_ENERGY_COST_MULTIPLIER = .8;
const EMPTY_ENERGY_REGEN_DELAY = .8;
const TEST_CONSUMABLE_COUNT = 99;
const ENEMY_FLAME_TURN_RATE = 1.6;
const ENEMY_SPRITE_TURN_RATE = 5.2;
const PLAYER_WALK_SPEED = 243;
const ALIEN_TROOP_COUNT = 3, ALIEN_TROOP_SPAWN_PROTECTION = 1, ALIEN_PROJECTILE_LIFETIME = 3, ALIEN_PROJECTILE_TURN_RATE = 2.4;
const UFO_DASH_SPEED_MULTIPLIER = 1.7, UFO_DASH_RANGE_MIN = 170, UFO_DASH_RANGE_SPAN = 240, UFO_DASH_DURATION_MIN = .36, UFO_DASH_DURATION_SPAN = .26;
const AUTO_AIM_SPEED_MULTIPLIER = .85;
export const UFO_WAVE_SPEED = 360;
const LASER_WEAPON_INDEX = 7, LASER_WEAPON_AMMO = 15;
const LASER_MAX_BEAM_FILL_DURATION = .35, LASER_BEAM_SPEED = Math.max(WALK_BOUNDS.width, WALK_BOUNDS.height) / LASER_MAX_BEAM_FILL_DURATION, LASER_BEAM_DURATION = .9, LASER_AMMO_INTERVAL = .3;
const REALITY_FLASH_CHANCE = .5;
export const REALITY_FLASH_PRELUDE = .1165, REALITY_FLASH_TRANSITION_IN = .066, REALITY_FLASH_CHILD_DURATION = .38, REALITY_FLASH_TRANSITION_OUT = .1875;
export const REALITY_FLASH_DURATION = REALITY_FLASH_PRELUDE + REALITY_FLASH_TRANSITION_IN + REALITY_FLASH_CHILD_DURATION + REALITY_FLASH_TRANSITION_OUT;
const MECH_LASER_LOCK_TIME = .2;
const MECH_LASER_TRACK_SPEED = 260;
const FLAMETHROWER_AMMO_AMOUNT = 50, FLAMETHROWER_FUEL_INTERVAL = .1;
const FOCUS_METER_MAX = 100, FOCUS_CANDY_CHARGE = 45, FOCUS_DRAIN_RATE = 8, FOCUS_TIME_SCALE = .35;
const VEST_DURABILITY = 3;
const CITY_PATROL_COLUMNS = Math.ceil(MAP.width / MAP.block), CITY_PATROL_ROWS = Math.ceil(MAP.height / MAP.block), MAX_ACTIVE_MECHS = 3;
export const INITIAL_CITY_PATROL_COUNT = 6, REINFORCEMENT_SCORE_STEP = 500;
const PLAYER_COLLISION_RADIUS = 13, PLAYER_FOOT_COLLISION_RADIUS = 5, PLAYER_EDGE_RADIUS_X = 9, PLAYER_EDGE_RADIUS_Y = 13;
const clamp = (n, a, b) => Math.max(a, Math.min(b, n));
const distance = (a, b) => Math.hypot(a.x - b.x, a.y - b.y);
function rotateToward(current, target, maxDelta) {
  const difference = Math.atan2(Math.sin(target - current), Math.cos(target - current));
  return current + clamp(difference, -maxDelta, maxDelta);
}
const actorGroup = e => e.airborne ? 'air' : 'ground';
const actorRadius = e => e.airborne ? 30 : e.kind === 'kid' ? 12 : e.vehicleType === 'tank' ? 32 : e.vehicleType === 'mech' ? 38 : e.vehicleType ? 28 : 15;
const isPedestrianActor = e => !e.airborne && (!e.vehicleType || e.vehicleType === 'specter');
const actorCollisionY = (actor, y) => y + (isPedestrianActor(actor) ? PLAYER_FOOT_OFFSET_Y : 0);
const actorBlocked = (actor, x, y, radius, world) => {
  const pedestrian = isPedestrianActor(actor);
  return blocked(x, actorCollisionY(actor, y), radius + (pedestrian ? 14 : 0), world, radius, radius, MAP.width, MAP.height, pedestrian ? 14 : 0, pedestrian ? 35 : 0);
};
const actorsCrowded = (a, b) => actorGroup(a) === actorGroup(b) && distance(a, b) < actorRadius(a) + actorRadius(b);
function segmentDistance(px, py, x1, y1, x2, y2) {
  const dx = x2 - x1, dy = y2 - y1, len = dx * dx + dy * dy;
  const t = len ? clamp(((px - x1) * dx + (py - y1) * dy) / len, 0, 1) : 0;
  return Math.hypot(px - (x1 + dx * t), py - (y1 + dy * t));
}
function rayLengthToWorldEdge(x, y, dx, dy) {
  const horizontal = dx > 0 ? (WALK_BOUNDS.width - x) / dx : dx < 0 ? -x / dx : Infinity;
  const vertical = dy > 0 ? (WALK_BOUNDS.height - y) / dy : dy < 0 ? -y / dy : Infinity;
  return Math.max(0, Math.min(horizontal, vertical));
}
function advanceLaserBeam(b, dt) {
  if (b.beamFilled) return;
  b.beamDistance = Math.min(b.beamLength, (b.beamDistance ?? 0) + LASER_BEAM_SPEED * dt);
  if (b.beamDistance >= b.beamLength) b.beamFilled = true;
}
function visibleLaserLength(b) { return b.beamFilled ? b.beamLength : Math.min(b.beamLength, b.beamDistance ?? 0) }
function buildingLimitedBeamLength(x, y, dx, dy, maxLength, world) {
  let nearest = 1;
  for (const building of world.buildings) {
    const bounds = { left: building.x, right: building.x + building.w, top: building.y, bottom: building.y + building.h };
    let start = 0, end = nearest;
    for (const [origin, delta, min, max] of [[x, dx * maxLength, bounds.left, bounds.right], [y, dy * maxLength, bounds.top, bounds.bottom]]) {
      if (Math.abs(delta) < 1e-9) {
        if (origin < min || origin > max) { start = 2; break }
        continue;
      }
      let near = (min - origin) / delta, far = (max - origin) / delta;
      if (near > far) [near, far] = [far, near];
      start = Math.max(start, near); end = Math.min(end, far);
      if (start > end) break;
    }
    if (start <= end && start >= 0 && start < nearest) nearest = start;
  }
  return maxLength * nearest;
}
function buildingImpactPoint(startX, startY, endX, endY, world, radius = 2) {
  const dx = endX - startX, dy = endY - startY, length = Math.hypot(dx, dy);
  if (!length || !segmentIntersectsBuilding(startX, startY, endX, endY, world, radius)) return null;
  const dirX = dx / length, dirY = dy / length;
  let clear = 0, blocked = length;
  for (let i = 0; i < 16; i++) {
    const middle = (clear + blocked) / 2;
    if (segmentIntersectsBuilding(startX, startY, startX + dirX * middle, startY + dirY * middle, world, radius)) blocked = middle;
    else clear = middle;
  }
  return { x: startX + dirX * clear, y: startY + dirY * clear };
}

export function getAvailableEnemyRanks(score, allowMech = true, allowUfo = false, allowSpecter = false) {
  return ALL_ENEMY_RANKS.filter(rank => rank.weight > 0 && score >= rank.minScore &&
    (allowMech || rank.id !== 'mech') && (allowUfo || rank.id !== 'ufo') && (allowSpecter || rank.id !== 'specter'));
}
export const shouldCallReinforcement = (score, nextScore) => score >= nextScore;
export const activePoliceLimit = score => Math.min(60, INITIAL_CITY_PATROL_COUNT + Math.floor(score / REINFORCEMENT_SCORE_STEP));
export const shouldPursuePolice = (currentlyPursuing, distanceToPlayer) => distanceToPlayer <= (currentlyPursuing ? MAP.block * 3 : MAP.block * 2);
export function getCityPatrolQuota(score) {
  return score >= 20000 ? 3 : score >= 5000 ? 2 : score >= 2500 ? 1 : 0;
}
export function getCityPatrolTarget(score) {
  const quota = getCityPatrolQuota(score);
  return quota ? CITY_PATROL_COLUMNS * CITY_PATROL_ROWS * quota : score >= 1500 ? 24 : INITIAL_CITY_PATROL_COUNT;
}
function choosePoliceRank(score, allowMech = true, allowUfo = false, allowSpecter = false) {
  const available = getAvailableEnemyRanks(score, allowMech, allowUfo, allowSpecter);
  const weightTotal = available.reduce((total, rank) => total + rank.weight, 0);
  let roll = Math.random() * weightTotal;
  for (const rank of available) { roll -= rank.weight; if (roll <= 0) return rank }
  return available[available.length - 1];
}
function makeEnemy(player, world, score = 0, viewport, rankOverride = null, spawnPoint = null, isPatrol = false) {
  const p = spawnPoint || randomOffscreenPoint(world, player, viewport);
  const rank = rankOverride || choosePoliceRank(score);
  return {
    kind: rank.kind || 'cop', x: p.x, y: p.y, rankId: rank.id, rankLabel: rank.label, points: rank.points,
    tier: ALL_ENEMY_RANKS.indexOf(rank), weaponIndex: rank.weaponIndex, uniform: rank.uniform, hp: rank.hp, maxHp: rank.hp, speed: rank.speed, vehicleType: rank.vehicleType || null, airborne: Boolean(rank.airborne), intangible: Boolean(rank.intangible),
    fireRate: rank.fireRate, shotSpeed: rank.shotSpeed, shotDamage: rank.shotDamage, contactDamage: rank.contactDamage, contactCool: 0, isPatrol, pursuing: !isPatrol, patrolTarget: null, patrolWait: 0, dashing: false, dashTimer: .25 + Math.random() * .3,
    angle: Math.atan2(player.y - p.y, player.x - p.x), cool: rank.id === 'specter' ? 0 : .4 + Math.random(), windup: 0, hide: 0, emerging: rank.intangible ? .9 : 0, helicopterShotCount: 0
  };
}
function releaseAlienTroops(s, ufo) {
  for (let i = 0; i < ALIEN_TROOP_COUNT; i++) {
    const angle = Math.PI * 2 * i / ALIEN_TROOP_COUNT, x = clamp(ufo.x + Math.cos(angle) * 38, 20, WALK_BOUNDS.width - 20), y = clamp(ufo.y + Math.sin(angle) * 38, 20, WALK_BOUNDS.height - 20);
    s.enemies.push({
      kind: 'alien', rankId: 'alienTroop', rankLabel: 'Tropa alienígena', x, y, hp: 6, maxHp: 6, speed: 70, points: 500, weaponIndex: null, airborne: false, hide: 0,
      fireRate: 1.1, shotSpeed: PLAYER_WALK_SPEED, shotDamage: 1, contactDamage: 0, contactCool: 0, angle: Math.atan2(s.player.y - y, s.player.x - x), cool: ALIEN_TROOP_SPAWN_PROTECTION, spawnProtection: ALIEN_TROOP_SPAWN_PROTECTION, windup: 0
    });
  }
}
function chooseKidHomeBuilding(world, visitBuilding) {
  const homes = world.houses.length ? world.houses : world.buildings;
  const measured = homes.filter(building => building !== visitBuilding)
    .map(building => ({ building, distance: distance(buildingExit(building), buildingExit(visitBuilding)) }));
  const distant = measured.filter(candidate => candidate.distance >= MAP.block * 2);
  const nearbyDistant = distant.filter(candidate => candidate.distance <= MAP.block * 4);
  const choices = nearbyDistant.length ? nearbyDistant : distant;
  if (choices.length) return choices[Math.floor(Math.random() * choices.length)].building;
  measured.sort((a, b) => b.distance - a.distance);
  return measured[0]?.building || visitBuilding;
}
export function createKidMonsterVariants(count) {
  const variants = [0, 1, 2, 3];
  for (let i = variants.length - 1; i > 0; i--) {
    const j = Math.floor(Math.random() * (i + 1));
    [variants[i], variants[j]] = [variants[j], variants[i]];
  }
  return variants.slice(0, count);
}
export function realityFlashChildLimit(visibleChildCount, random = Math.random) {
  const count = Math.max(0, Math.floor(visibleChildCount));
  if (count === 0) return 0;
  if (count === 1) return 1;
  const minimumRevealCount = Math.ceil(count / 2);
  const weights = Array.from({ length: count - minimumRevealCount }, (_, index) => {
    const revealCount = minimumRevealCount + index, distance = Math.abs(revealCount - count / 2);
    return Math.max(1, Math.floor((count + 1) / 2) - Math.ceil(distance));
  });
  const totalWeight = weights.reduce((total, weight) => total + weight, 0);
  let roll = random() * totalWeight;
  for (let index = 0; index < weights.length; index++) {
    roll -= weights[index];
    if (roll < 0) return minimumRevealCount + index;
  }
  return count - 1;
}
export function realityFlashChildrenInRange(enemies, view, viewport) {
  const center = view || { x: 0, y: 0 }, halfWidth = (viewport?.width || 1280) * 0.3, halfHeight = (viewport?.height || 720) * 0.3;
  return enemies.filter(enemy => enemy.kind === 'kid' && enemy.hide <= 0 &&
    Math.abs(enemy.x - center.x) <= halfWidth && Math.abs(enemy.y - center.y) <= halfHeight);
}
export function realityFlashHasEnoughVisibleChildren(enemies, view, viewport) {
  const center = view || { x: 0, y: 0 }, halfWidth = (viewport?.width || 1280) * 0.3, halfHeight = (viewport?.height || 720) * 0.3;
  let visibleCount = 0, visibleChildCount = 0;
  for (const enemy of enemies) {
    if (!(enemy.hide <= 0) || Math.abs(enemy.x - center.x) > halfWidth || Math.abs(enemy.y - center.y) > halfHeight) continue;
    visibleCount++;
    if (enemy.kind === 'kid') visibleChildCount++;
  }
  return visibleCount > 0 && visibleChildCount * 2 >= visibleCount;
}
function makeKid(player, world, minDistance = 150, maxDistance = 720, building = null, spawnOffset = { x: 0, y: 0 }, homeBuilding = null, monsterVariant = null) {
  const exit = building ? buildingExit(building) : randomBuildingExit(world, player, minDistance, maxDistance);
  const home = buildingExit(homeBuilding || chooseKidHomeBuilding(world, exit.building));
  return {
    kind: 'kid', x: exit.x + spawnOffset.x, y: exit.y + spawnOffset.y, homeBuilding: home.building, homeX: home.homeX, homeY: home.homeY, hp: 1, maxHp: 1,
    visitBuilding: exit.building, previousBuilding: null, visitX: exit.x, visitY: exit.y, houseWait: 2 + Math.random() * 3, waitingAtHouse: true,
    monsterVariant: monsterVariant ?? Math.floor(Math.random() * 4), speed: 34, angle: Math.random() * Math.PI * 2, cool: .4 + Math.random(), goingHome: false, emerging: .55, hide: 0
  };
}
function nextKidBuilding(world, currentBuilding, previousBuilding) {
  const nearby = world.buildings.filter(building => building !== currentBuilding && building !== previousBuilding)
    .map(building => ({ building, distance: distance(buildingExit(building), buildingExit(currentBuilding)) }))
    .filter(candidate => candidate.distance <= MAP.block * 2)
    .sort((a, b) => a.distance - b.distance).slice(0, 6);
  return nearby.length ? nearby[Math.floor(Math.random() * nearby.length)].building : currentBuilding;
}

export function createGame(world) {
  const state = {
    world, active: false, paused: false, over: false, testMode: false, elapsed: 0, worldTime: 0, focusActive: false, focusRequiresRelease: false, realityFlashSpent: 0, realityFlashTrigger: null, realityFlashTimer: 0, realityFlashDuration: 0, realityFlashActive: false, realityFlashKids: null, autoAimActive: false, autoAimTarget: null, actorSpatialIndex: null, kills: 0, alerted: false, nextReinforcementScore: REINFORCEMENT_SCORE_STEP, policeSpawned: 0, helicoptersSpawned: 0, mechsSpawned: 0, ufosSpawned: 0, spectersSpawned: 0, ufoRespawnTimer: 0, patrolSpawnTimer: 0,
    enemies: [], drops: [], shots: [], flames: [], playerLaserBeam: null, playerFlame: null, laserTriggerHeld: false, flameTriggerHeld: false, particles: [], events: [], toast: '', toastTime: 0, boost: 0, camera: null, viewport: { width: 1280, height: 720 },
    player: {
      x: MAP.width / 2, y: MAP.height / 2, hp: 5, maxHp: 5, energy: 100, energySpentThisStep: false, energyRegenDelay: 0, candy: 0, focus: 0, ufoWaves: 0, armor: 0, score: 0, weapon: 0, owned: [true, false, false, false, false, false, false, false, false],
      ammo: [0, 0, 0, 0, 0, 0, 0, 0, 0], heals: 0, fx: 0, fy: 1, lastMoveX: 0, lastMoveY: 1, dashX: 0, dashY: 1, attackWait: 0, attackButtonHeld: false, attackAnim: 0, attackDuration: .16, attackWeapon: 0, dash: 0, invuln: 0, hitFlash: 0
    }
  };
  for (let i = 0; i < 6; i++)state.enemies.push(makeKid(state.player, world, 90, 420));
  return state;
}

function tell(s, message) { s.toast = message; s.toastTime = 1.8 }
function spend(s, cost, allowPartial = false) {
  const p = s.player, paid = cost * (s.boost > 0 ? BOOST_ENERGY_COST_MULTIPLIER : 1);
  if (p.energy <= 0 || (!allowPartial && p.energy < paid)) { tell(s, 'ENERGÍA INSUFICIENTE'); return false }
  p.energy = Math.max(0, p.energy - (allowPartial ? Math.min(p.energy, paid) : paid));
  p.energySpentThisStep = true; p.energyRegenDelay = p.energy === 0 ? EMPTY_ENERGY_REGEN_DELAY : .2; return true
}
export function awakenPolice(s) {
  if (s.alerted) return;
  s.alerted = true;
  s.events.push('alert');
}
function policeSpawnPoint(s, viewport, rank) {
  const radius = actorRadius({ kind: 'cop', airborne: Boolean(rank.airborne), vehicleType: rank.vehicleType });
  const direction = s.player.hasMoved ? { x: s.player.lastMoveX, y: s.player.lastMoveY } : null, viewCenter = s.camera || s.player;
  let bestPoint = null, bestClearance = -Infinity;
  for (let i = 0; i < 32; i++) {
    const point = randomOffscreenPoint(s.world, viewCenter, viewport, direction);
    const clearance = s.enemies.reduce((nearest, other) => Math.min(nearest,
      distance(point, other) - radius - actorRadius(other) - 28), Infinity);
    if (clearance >= 0) return point;
    if (clearance > bestClearance) { bestPoint = point; bestClearance = clearance }
  }
  return bestPoint || randomOffscreenPoint(s.world, viewCenter, viewport, direction);
}
function specterSpawnPoint(s, viewport) {
  const p = s.player, view = s.camera || p, marginX = Math.min(48, viewport.width * .2), marginY = Math.min(48, viewport.height * .2);
  const minX = Math.max(0, view.x - viewport.width / 2 + marginX), maxX = Math.min(WALK_BOUNDS.width, view.x + viewport.width / 2 - marginX);
  const minY = Math.max(0, view.y - viewport.height / 2 + marginY), maxY = Math.min(WALK_BOUNDS.height, view.y + viewport.height / 2 - marginY);
  const minDistance = Math.min(220, Math.min(viewport.width, viewport.height) * .3);
  let bestPoint = null, bestDistance = -1;
  for (let i = 0; i < 48; i++) {
    const point = { x: minX + Math.random() * (maxX - minX), y: minY + Math.random() * (maxY - minY) }, distanceFromPlayer = distance(point, p);
    if (distanceFromPlayer > bestDistance) { bestPoint = point; bestDistance = distanceFromPlayer }
    if (distanceFromPlayer >= minDistance) return point;
  }
  return bestPoint || { x: clamp(p.x, minX, maxX), y: clamp(p.y, minY, maxY) };
}
function choosePatrolRank(score) {
  const available = POLICE_RANKS.filter(rank => score >= rank.minScore && !rank.airborne && rank.id !== 'mech');
  const weightTotal = available.reduce((total, rank) => total + rank.weight, 0);
  let roll = Math.random() * weightTotal;
  for (const rank of available) { roll -= rank.weight; if (roll <= 0) return rank }
  return available[available.length - 1];
}
function patrolWaypoint(s, actor) {
  const radius = actorRadius(actor), column = actor.patrolColumn ?? Math.min(CITY_PATROL_COLUMNS - 1, Math.floor(actor.x / MAP.block)), row = actor.patrolRow ?? Math.min(CITY_PATROL_ROWS - 1, Math.floor(actor.y / MAP.block));
  const minX = column * MAP.block, maxX = Math.min(MAP.width, (column + 1) * MAP.block);
  const minY = row * MAP.block, maxY = Math.min(MAP.height, (row + 1) * MAP.block);
  let best = null, bestDistance = -Infinity;
  for (let i = 0; i < 48; i++) {
    const point = { x: minX + radius + Math.random() * Math.max(0, maxX - minX - radius * 2), y: minY + radius + Math.random() * Math.max(0, maxY - minY - radius * 2) };
    if (actorBlocked(actor, point.x, point.y, radius, s.world)) continue;
    const separation = distance(actor, point);
    if (separation > bestDistance) { best = point; bestDistance = separation }
  }
  return best || { x: actor.x, y: actor.y };
}
function spawnCityPatrol(s, column, row) {
  const rank = choosePatrolRank(s.player.score), radius = actorRadius({ kind: 'cop', airborne: false, vehicleType: rank.vehicleType });
  const minX = column * MAP.block, maxX = Math.min(MAP.width, (column + 1) * MAP.block);
  const minY = row * MAP.block, maxY = Math.min(MAP.height, (row + 1) * MAP.block);
  let best = null, bestClearance = -Infinity;
  for (let i = 0; i < 80; i++) {
    const point = { x: minX + Math.random() * (maxX - minX), y: minY + Math.random() * (maxY - minY) };
    if (actorBlocked({ kind: 'cop', airborne: Boolean(rank.airborne), vehicleType: rank.vehicleType }, point.x, point.y, radius, s.world)) continue;
    const clearance = s.enemies.reduce((nearest, other) => {
      if (other.kind !== 'cop' || !other.isPatrol) return nearest;
      return Math.min(nearest, distance(point, other) - radius - actorRadius(other) - 260);
    }, distance(point, s.player) - 520);
    if (clearance > bestClearance) { best = point; bestClearance = clearance }
    if (clearance >= 0) break;
  }
  if (!best) return false;
  const patrol = makeEnemy(s.player, s.world, s.player.score, s.viewport, rank, best, true);
  patrol.patrolColumn = column; patrol.patrolRow = row;
  patrol.patrolTarget = patrolWaypoint(s, patrol);
  s.enemies.push(patrol); s.policeSpawned++;
  return true;
}
function cityPatrolOccupancy(s) {
  const occupancy = Array(CITY_PATROL_COLUMNS * CITY_PATROL_ROWS).fill(0);
  for (const patrol of s.enemies) {
    if (patrol.kind !== 'cop' || !patrol.isPatrol) continue;
    const column = clamp(patrol.patrolColumn ?? Math.floor(patrol.x / MAP.block), 0, CITY_PATROL_COLUMNS - 1);
    const row = clamp(patrol.patrolRow ?? Math.floor(patrol.y / MAP.block), 0, CITY_PATROL_ROWS - 1);
    occupancy[row * CITY_PATROL_COLUMNS + column]++;
  }
  return occupancy;
}
function assignPatrolBlock(s, actor) {
  const occupancy = cityPatrolOccupancy(s), minimum = Math.min(...occupancy);
  const sectors = occupancy.map((count, index) => count === minimum ? index : -1).filter(index => index >= 0);
  const sector = sectors[Math.floor(Math.random() * sectors.length)];
  actor.isPatrol = true; actor.pursuing = false; actor.patrolColumn = sector % CITY_PATROL_COLUMNS; actor.patrolRow = Math.floor(sector / CITY_PATROL_COLUMNS);
  actor.patrolTarget = patrolWaypoint(s, actor); actor.patrolWait = 0;
}
function updateCityPatrols(s, dt) {
  const patrols = s.enemies.filter(e => e.kind === 'cop' && e.isPatrol);
  const target = getCityPatrolTarget(s.player.score), quota = getCityPatrolQuota(s.player.score);
  const occupancy = cityPatrolOccupancy(s);
  if (quota === 0 && patrols.length >= target) { s.patrolSpawnTimer = 0; return }
  const underQuota = occupancy.filter(count => count < quota), minimum = underQuota.length ? Math.min(...underQuota) : Math.min(...occupancy);
  const sectors = quota > 0 ? occupancy.map((count, index) => count < quota && count === minimum ? index : -1).filter(index => index >= 0) : occupancy.map((count, index) => count === minimum ? index : -1).filter(index => index >= 0);
  if (quota > 0 && sectors.length === 0) { s.patrolSpawnTimer = 0; return }
  s.patrolSpawnTimer = Math.max(0, s.patrolSpawnTimer - dt);
  if (s.patrolSpawnTimer > 0) return;
  const sector = sectors[Math.floor(Math.random() * sectors.length)];
  if (spawnCityPatrol(s, sector % CITY_PATROL_COLUMNS, Math.floor(sector / CITY_PATROL_COLUMNS)))
    s.patrolSpawnTimer = Math.max(.45, 1.5 / (1 + s.player.score / 15000));
  else s.patrolSpawnTimer = .5;
}
function spawnPolice(s, count = 1) {
  const activeLimit = activePoliceLimit(s.player.score);
  const viewport = s.viewport;
  let spawned = 0;
  for (let i = 0; i < count; i++) {
    if (s.enemies.filter(e => e.kind !== 'kid' && !e.isPatrol).length >= activeLimit) break;
    const firstHelicopter = s.player.score >= ALL_ENEMY_RANKS.find(rank => rank.id === 'helicopter').minScore && s.helicoptersSpawned === 0;
    const activeMechs = s.enemies.filter(e => e.rankId === 'mech').length;
    const mechReady = s.player.score >= ALL_ENEMY_RANKS.find(rank => rank.id === 'mech').minScore && s.helicoptersSpawned > s.mechsSpawned && activeMechs < MAX_ACTIVE_MECHS;
    const ufoReady = s.player.score >= ALL_ENEMY_RANKS.find(rank => rank.id === 'ufo').minScore && s.mechsSpawned > 0 && s.ufoRespawnTimer <= 0 && !s.enemies.some(e => e.rankId === 'ufo');
    const specterReady = s.player.score >= ALL_ENEMY_RANKS.find(rank => rank.id === 'specter').minScore && s.ufosSpawned > 0;
    let rankOverride = null;
    if (firstHelicopter) rankOverride = POLICE_RANKS.find(rank => rank.id === 'helicopter');
    else if (mechReady && s.mechsSpawned === 0) rankOverride = POLICE_RANKS.find(rank => rank.id === 'mech');
    else if (ufoReady && s.ufosSpawned === 0) rankOverride = SPECIAL_ENEMY_RANKS.find(rank => rank.id === 'ufo');
    else if (specterReady && s.spectersSpawned === 0) rankOverride = SPECIAL_ENEMY_RANKS.find(rank => rank.id === 'specter');
    else if (ufoReady && s.ufosSpawned > 0) rankOverride = SPECIAL_ENEMY_RANKS.find(rank => rank.id === 'ufo');
    const rank = rankOverride || choosePoliceRank(s.player.score, mechReady, ufoReady, specterReady);
    const spawnPoint = rank.id === 'specter' ? specterSpawnPoint(s, viewport) : policeSpawnPoint(s, viewport, rank);
    const enemy = makeEnemy(s.player, s.world, s.player.score, viewport, rank, spawnPoint);
    s.enemies.push(enemy);
    if (enemy.rankId === 'helicopter') { s.helicoptersSpawned++; s.events.push('helicopterArrive') }
    if (enemy.rankId === 'exosuit') s.events.push('exosuitArrive');
    if (enemy.rankId === 'mech') { s.mechsSpawned++; s.events.push('mechArrive') }
    if (enemy.rankId === 'ufo') { s.ufosSpawned++; s.events.push('ufoArrive') }
    if (enemy.rankId === 'specter') { s.spectersSpawned++; s.events.push('specterArrive') }
    s.policeSpawned++; spawned++;
  }
  return spawned > 0;
}
function testSpawnPoint(s, rank) {
  const viewport = s.viewport, actor = { kind: rank.kind || 'cop', airborne: Boolean(rank.airborne), vehicleType: rank.vehicleType || null };
  const helicopter = rank.id === 'helicopter', radius = actorRadius(actor);
  const maxRadius = helicopter ? Math.min(320, Math.max(230, viewport.width * .38)) : Math.max(100, Math.min(340, viewport.width * .42, viewport.height * .42));
  const minRadius = helicopter ? Math.min(250, maxRadius) : Math.min(190, maxRadius * .62);
  for (let attempt = 0; attempt < 120; attempt++) {
    const angle = helicopter ? (Math.random() < .5 ? 0 : Math.PI) + (Math.random() - .5) * .45 : Math.random() * Math.PI * 2;
    const distanceFromPlayer = minRadius + Math.random() * (maxRadius - minRadius);
    const point = { x: s.player.x + Math.cos(angle) * distanceFromPlayer, y: s.player.y + Math.sin(angle) * distanceFromPlayer };
    if (point.x < radius + 20 || point.y < radius + 20 || point.x > MAP.width - radius - 20 || point.y > MAP.height - radius - 20) continue;
    if (!actor.airborne && rank.id !== 'specter' && actorBlocked(actor, point.x, point.y, radius, s.world)) continue;
    const candidate = { ...actor, ...point };
    if (s.enemies.some(other => actorsCrowded(candidate, other))) continue;
    return point;
  }
  return null;
}
export function spawnTestEnemies(s, enemyId, count = 1) {
  if (!s.testMode || !s.active || s.over) return 0;
  const amount = clamp(Number.isFinite(count) ? Math.floor(count) : 1, 1, 8);
  const kid = enemyId === 'kid', rank = ALL_ENEMY_RANKS.find(enemy => enemy.id === enemyId);
  if (!kid && !rank) return 0;
  let spawned = 0;
  for (let i = 0; i < amount; i++) {
    if (kid) {
      const maxDistance = Math.min(320, s.viewport.width * .4, s.viewport.height * .4);
      s.enemies.push(makeKid(s.player, s.world, 80, Math.max(81, maxDistance)));
      spawned++; continue;
    }
    const point = testSpawnPoint(s, rank);
    if (!point) break;
    s.enemies.push(makeEnemy(s.player, s.world, 0, s.viewport, rank, point));
    if (rank.id === 'helicopter') s.events.push('helicopterArrive');
    if (rank.id === 'exosuit') s.events.push('exosuitArrive');
    if (rank.id === 'mech') s.events.push('mechArrive');
    if (rank.id === 'ufo') s.events.push('ufoArrive');
    if (rank.id === 'specter') s.events.push('specterArrive');
    spawned++;
  }
  return spawned;
}
function drop(s, type, x, y, extra = {}) { s.drops.push({ type, x, y, ...extra, bob: Math.random() * 6, life: 30 }) }
function dropAmmo(s, x, y, rankId) {
  const eligible = rankId === 'exosuit' ? [2, 3, 4, 5, 6, 8] : [2, 3, 4, 5, 6];
  const owned = eligible.filter(index => s.player.owned[index]);
  if (!owned.length) {
    const fallbackIndex = rankId === 'officer' ? 2 : rankId === 'soldier' ? 3 : null;
    const weaponIndex = fallbackIndex ?? (Math.random() < .5 ? 2 : 3);
    drop(s, weaponIndex === 2 ? 'pistol' : 'shotgun', x, y);
    return;
  }
  const weaponIndex = owned[Math.floor(Math.random() * owned.length)];
  const amount = [0, 0, 8, 5, 3, 2, 30, LASER_WEAPON_AMMO, FLAMETHROWER_AMMO_AMOUNT][weaponIndex];
  drop(s, 'ammo', x, y, { weaponIndex, amount });
}
function flamethrowerAttack(s, source, dx, dy, owner) {
  const length = Math.hypot(dx, dy) || 1; dx /= length; dy /= length;
  const continuous = owner === 'player', initialAngle = owner === 'enemy' && Number.isFinite(source.angle) ? source.angle : Math.atan2(dy, dx), flame = {
    x: source.x + dx * 18, y: source.y + dy * 18, originX: source.x, originY: source.y, dirX: Math.cos(initialAngle), dirY: Math.sin(initialAngle),
    angle: initialAngle, range: 112, damageRange: 130, spread: .58, life: continuous ? Infinity : .78, maxLife: continuous ? Infinity : .78, growthDuration: continuous ? .12 : .15,
    age: 0, continuous, sourceActor: owner === 'enemy' ? source : null, fuelTimer: FLAMETHROWER_FUEL_INTERVAL, damage: continuous ? WEAPONS[8].damage : source.shotDamage, owner, visibleRange: 0,
    hitTargets: continuous ? new Map() : new Set(), hitPlayer: false
  };
  s.flames.push(flame);
  if (continuous) s.playerFlame = flame;
  s.events.push(owner === 'player' ? 'flamethrowerShot' : 'enemyFlamethrower');
}
function advanceFlames(s, realDt, worldDt) {
  for (let i = s.flames.length - 1; i >= 0; i--) {
    const flame = s.flames[i], dt = flame.owner === 'player' ? realDt : worldDt;
    if (flame.continuous) {
      flame.age += dt; flame.originX = s.player.x; flame.originY = s.player.y; flame.dirX = s.player.fx; flame.dirY = s.player.fy;
      flame.x = s.player.x + flame.dirX * 18; flame.y = s.player.y + flame.dirY * 18; flame.angle = Math.atan2(flame.dirY, flame.dirX);
      flame.fuelTimer -= dt;
      while (flame.fuelTimer <= 0) {
        if (s.player.ammo[8] <= 0) { s.flames.splice(i, 1); s.playerFlame = null; break }
        s.player.ammo[8]--; flame.fuelTimer += FLAMETHROWER_FUEL_INTERVAL;
      }
      if (s.playerFlame !== flame) continue;
    } else if (flame.sourceActor) {
      flame.originX = flame.sourceActor.x; flame.originY = flame.sourceActor.y;
      const dx = s.player.x - flame.originX, dy = s.player.y - flame.originY, length = Math.hypot(dx, dy) || 1;
      flame.angle = rotateToward(flame.angle, Math.atan2(dy, dx), ENEMY_FLAME_TURN_RATE * dt);
      flame.dirX = Math.cos(flame.angle); flame.dirY = Math.sin(flame.angle);
      flame.x = flame.originX + flame.dirX * 18; flame.y = flame.originY + flame.dirY * 18;
    }
    const age = flame.continuous ? flame.age : flame.maxLife - flame.life + dt;
    const progress = clamp(age / flame.growthDuration, 0, 1), activeRange = Math.min(flame.damageRange * progress, buildingLimitedBeamLength(flame.originX, flame.originY, flame.dirX, flame.dirY, flame.damageRange * progress, s.world)), minimumDot = Math.cos(flame.spread);
    flame.visibleRange = Math.min(flame.range * progress, buildingLimitedBeamLength(flame.originX, flame.originY, flame.dirX, flame.dirY, flame.range * progress, s.world));
    if (flame.owner === 'player') {
      for (const enemy of [...s.enemies]) {
        const nextHit = flame.continuous ? flame.hitTargets.get(enemy) : null;
        if (enemy.intangible || (!flame.continuous && flame.hitTargets.has(enemy)) || (flame.continuous && nextHit !== undefined && flame.age < nextHit)) continue;
        const vx = enemy.x - flame.originX, vy = enemy.y - flame.originY, distanceToEnemy = Math.hypot(vx, vy) || 1;
        const clearPath = buildingLimitedBeamLength(flame.originX, flame.originY, vx / distanceToEnemy, vy / distanceToEnemy, distanceToEnemy, s.world) >= distanceToEnemy - .01;
        if (clearPath && distanceToEnemy <= activeRange &&
          (distanceToEnemy < 16 || (vx * flame.dirX + vy * flame.dirY) / distanceToEnemy >= minimumDot)) {
          if (flame.continuous) flame.hitTargets.set(enemy, flame.age + WEAPONS[8].rate);
          else flame.hitTargets.add(enemy);
          hitEnemy(s, enemy, flame.damage);
        }
      }
    } else if (!flame.hitPlayer) {
      const vx = s.player.x - flame.originX, vy = s.player.y - flame.originY, distanceToPlayer = Math.hypot(vx, vy) || 1;
      const clearPath = buildingLimitedBeamLength(flame.originX, flame.originY, vx / distanceToPlayer, vy / distanceToPlayer, distanceToPlayer, s.world) >= distanceToPlayer - .01;
      if (clearPath && distanceToPlayer <= activeRange &&
        (distanceToPlayer < 16 || (vx * flame.dirX + vy * flame.dirY) / distanceToPlayer >= minimumDot)) {
        flame.hitPlayer = true; hurtPlayer(s, flame.damage);
      }
    }
    if (!flame.continuous) { flame.life -= dt; if (flame.life <= 0) s.flames.splice(i, 1) }
  }
}
function fireEnemyWeapon(s, e, dx, dy, pressure = 1) {
  if (e.weaponIndex === 8) {
    flamethrowerAttack(s, e, dx, dy, 'enemy'); e.cool = (e.fireRate + Math.random() * .1) / pressure; return;
  }
  const weapon = e.weaponIndex, spread = weapon === 3 ? .28 : 0, count = weapon === 3 ? 5 : 1;
  const projectileType = weapon === 4 ? 'enemyRocket' : weapon === 3 ? 'enemyPellet' : weapon === 6 ? 'enemyMachine' : 'enemyBullet';
  const collidesWithBuildings = !e.airborne;
  const slowNonShotgunBullet = weapon !== 3 && e.shotSpeed <= 300;
  const remainingRange = slowNonShotgunBullet || weapon === 6 ? undefined : weapon === 3 ? 195 : weapon === 2 ? 340 : weapon === 4 ? 520 : undefined;
  s.events.push(e.airborne ? 'helicopterGun' : weapon === 2 ? 'enemyPistol' : weapon === 3 ? 'enemyShotgun' : weapon === 4 ? 'enemyBazooka' : 'enemyMachinegun');
  for (let i = 0; i < count; i++) {
    const offset = count === 1 ? 0 : (i / (count - 1) - .5) * spread, angle = Math.atan2(dy, dx) + offset;
    s.shots.push({
      x: e.x, y: e.y, vx: Math.cos(angle) * e.shotSpeed * Math.sqrt(pressure), vy: Math.sin(angle) * e.shotSpeed * Math.sqrt(pressure),
      owner: 'cop', damage: weapon === 3 ? 1 : e.shotDamage, projectileType, explosionRadius: weapon === 4 ? 58 : 0,
      remainingRange, collidesWithBuildings
    });
  }
  e.cool = (e.fireRate + Math.random() * .25) / pressure;
}
function hitEnemy(s, e, damage, canHitIntangible = false) {
  if ((e.intangible && !canHitIntangible) || (e.spawnProtection ?? 0) > 0) return;
  e.hp -= damage; s.events.push('enemyHit');
  for (let i = 0; i < 5; i++)s.particles.push({ x: e.x, y: e.y, vx: (Math.random() - .5) * 90, vy: (Math.random() - .5) * 90, life: .35, color: e.kind === 'cop' ? '#df7567' : '#efa958' });
  if (s.alerted === false) awakenPolice(s);
  if (e.hp > 0) return;
  if (e.rankId === 'ufo') { s.ufoRespawnTimer = 25; releaseAlienTroops(s, e) }
  const reward = e.kind === 'kid' ? KID_POINTS : e.points;
  s.player.score += reward; s.kills++;
  if (s.alerted && shouldCallReinforcement(s.player.score, s.nextReinforcementScore) && spawnPolice(s, 1))
    s.nextReinforcementScore = s.player.score + REINFORCEMENT_SCORE_STEP;
  s.events.push('enemyDown');
  if (e.kind === 'kid') {
    if (Math.random() < .8) drop(s, Math.random() < .15 ? 'focusCandy' : 'candy', e.x, e.y);
    if (Math.random() < .14) drop(s, 'knife', e.x + 12, e.y);
    tell(s, '+ ' + reward + ' PUNTOS');
  } else {
    if (e.rankId === 'ufo') drop(s, 'waveCharge', e.x, e.y);
    const tier = e.tier || 0;
    const weaponChance = Math.min(.52, .28 + tier * .035), ammoChance = Math.min(.72, .32 + tier * .055), healChance = Math.min(.48, .18 + tier * .04);
    if (e.rankId === 'mech') drop(s, 'laser', e.x, e.y, { amount: LASER_WEAPON_AMMO });
    else if (e.rankId === 'exosuit') drop(s, 'flamethrower', e.x, e.y, { amount: FLAMETHROWER_AMMO_AMOUNT });
    else if (e.weaponIndex && Math.random() < weaponChance) {
      const index = e.rankId === 'patrol' && Math.random() < .5 ? 3 : e.weaponIndex;
      drop(s, ({ 2: 'pistol', 3: 'shotgun', 4: 'bazooka', 5: 'grenade', 6: 'machinegun', 8: 'flamethrower' })[index], e.x, e.y);
    }
    if (Math.random() < ammoChance) dropAmmo(s, e.x - 12, e.y + 8, e.rankId);
    if (Math.random() < healChance) drop(s, 'medkit', e.x + 12, e.y);
    if (Math.random() < Math.min(.3, .1 + tier * .025)) drop(s, 'vest', e.x - 10, e.y - 12);
    if (e.vehicleType) {
      const specialCandyChance = Math.min(.3, .15 + tier * .025);
      drop(s, Math.random() < specialCandyChance ? 'focusCandy' : 'candy', e.x, e.y + 14);
      if (Math.random() < Math.min(.5, .18 + tier * .04)) drop(s, 'grenade', e.x + 14, e.y - 10);
    } else if (Math.random() < Math.min(.65, .12 + tier * .09)) drop(s, 'candy', e.x, e.y + 14);
    tell(s, '+ ' + reward + ' · ' + e.rankLabel.toUpperCase());
  }
  removeEnemy(s, e);
}

function meleeStrike(s, weapon) {
  const p = s.player;
  const targets = s.enemies.slice().filter(e => {
    const dx = e.x - p.x, dy = e.y - p.y, d = Math.hypot(dx, dy) || 1;
    return !e.intangible && !e.airborne && d < weapon.range && ((dx * p.fx + dy * p.fy) / d) > -.05
  }).sort((a, b) => distance(p, a) - distance(p, b));
  if (targets.length) hitEnemy(s, targets[0], weapon.damage);
}
function explode(s, x, y, radius, damage, owner = 'player') {
  s.events.push(owner === 'player' ? 'playerExplosion' : 'enemyExplosion');
  if (owner === 'player') for (const e of [...s.enemies]) {
    const d = distance({ x, y }, e);
    if (d <= radius && s.enemies.includes(e) && !e.intangible) hitEnemy(s, e, Math.max(1, Math.round(damage * (1 - d / radius))));
  }
  else if (distance({ x, y }, s.player) <= radius) hurtPlayer(s, damage);
  for (let i = 0; i < 22; i++) { const angle = Math.random() * Math.PI * 2, speed = 30 + Math.random() * 150; s.particles.push({ x, y, vx: Math.cos(angle) * speed, vy: Math.sin(angle) * speed, life: .3 + Math.random() * .3, color: i % 2 ? '#f5b05d' : '#e76d4f' }) }
}
function attack(s) {
  const p = s.player, w = WEAPONS[p.weapon]; if (p.attackWait > 0) return;
  const rate = w.rate;
  if (w.kind === 'ranged' || w.kind === 'throwable') {
    if (p.ammo[p.weapon] <= 0) {
      const fists = WEAPONS[0]; if (!spend(s, fists.cost)) return;
      p.attackWait = fists.rate; p.attackAnim = .16; p.attackDuration = .16; p.attackWeapon = 0; s.events.push('fistAttack'); tell(s, 'SIN MUNICIÓN · GOLPE');
      meleeStrike(s, fists); return;
    }
    p.attackWait = rate; p.attackAnim = .16; p.attackDuration = .16; p.attackWeapon = p.weapon; p.ammo[p.weapon]--;
    if (p.weapon === 8) { flamethrowerAttack(s, p, p.fx, p.fy, 'player'); return }
    if (p.weapon === 7) {
      const dx = p.fx, dy = p.fy, x = p.x + dx * 22, y = p.y + dy * 22;
      const beam = {
        x, y, vx: dx, vy: dy, beamLength: rayLengthToWorldEdge(x, y, dx, dy), beamDistance: 0, beamFilled: false, remainingTime: Infinity, ammoTimer: LASER_AMMO_INTERVAL,
        elapsed: 0, targetCooldowns: new Map(), continuous: true, owner: 'player', damage: w.damage, projectileType: 'laser', collidesWithBuildings: true
      };
      s.shots.push(beam); s.playerLaserBeam = beam;
      s.events.push('laserShot'); return;
    }
    s.events.push(['', '', 'pistolShot', 'shotgunShot', 'bazookaShot', 'grenadeThrow', 'machinegunShot', 'laserShot'][p.weapon] || 'pistolShot');
    const projectileType = p.weapon === 7 ? 'laser' : p.weapon === 4 ? 'rocket' : p.weapon === 5 ? 'grenade' : p.weapon === 3 ? 'pellet' : p.weapon === 6 ? 'machine' : p.weapon === 2 ? 'pistolBullet' : 'bullet';
    const count = w.pellets || 1, spread = w.spread || 0;
    const collidesWithBuildings = true;
    for (let i = 0; i < count; i++) {
      const offset = count === 1 ? 0 : (i / (count - 1) - .5) * spread, angle = Math.atan2(p.fy, p.fx) + offset, speed = w.projectileSpeed || 500;
      s.shots.push({
        x: p.x + Math.cos(angle) * 22, y: p.y + Math.sin(angle) * 22, vx: Math.cos(angle) * speed, vy: Math.sin(angle) * speed, owner: 'player', damage: w.damage,
        projectileType, explosionRadius: w.explosionRadius || 0, fuse: w.fuse || 0, remainingRange: p.weapon === 2 || p.weapon === 6 ? undefined : w.range, collidesWithBuildings
      });
    }
    return;
  }
  if (!spend(s, w.cost)) return;
  const swingDuration = p.weapon === 1 ? .28 : .16;
  p.attackWait = rate; p.attackAnim = swingDuration; p.attackDuration = swingDuration; p.attackWeapon = p.weapon; s.events.push(p.weapon === 1 ? 'knifeAttack' : 'fistAttack');
  meleeStrike(s, w);
}

function dash(s) {
  if (!spend(s, 23, true)) return;
  const p = s.player; p.dash = .19; p.dashX = p.lastMoveX; p.dashY = p.lastMoveY;
  s.events.push('dash');
}
function useCandy(s) {
  const p = s.player; if (s.boost > 0 && p.energy > 0) { tell(s, 'FRENESÍ YA ACTIVO'); return }
  if (!p.candy) { tell(s, 'NO LLEVAS DULCES'); return }
  p.candy--; p.energy = 100; s.boost = CANDY_BOOST_DURATION; s.events.push('sweet');
  tell(s, 'FRENESÍ ACTIVADO · ENERGÍA AL MÁXIMO');
}
function useUfoWave(s) {
  const p = s.player;
  if (p.ufoWaves <= 0) return
  p.ufoWaves--;
  const maxRadius = Math.max(Math.hypot(p.x, p.y), Math.hypot(WALK_BOUNDS.width - p.x, p.y), Math.hypot(p.x, WALK_BOUNDS.height - p.y), Math.hypot(WALK_BOUNDS.width - p.x, WALK_BOUNDS.height - p.y));
  s.shots.push({ x: p.x, y: p.y, vx: 0, vy: 0, owner: 'player', projectileType: 'ufoWave', damage: 3, radius: 0, maxRadius, expansionSpeed: 620, hitEnemies: new Set() });
  s.events.push('ufoWave'); tell(s, 'ONDA EXPANSIVA ACTIVADA');
}
function cycleWeapon(s, direction = 1) {
  const p = s.player, usable = [];
  for (let i = 0; i < WEAPONS.length; i++)if (p.owned[i]) usable.push(i);
  const current = usable.indexOf(p.weapon), step = Math.sign(direction);
  if (step) p.weapon = usable[(current + step + usable.length) % usable.length];
  s.events.push('weaponSwitch'); tell(s, WEAPONS[p.weapon].name.toUpperCase());
}
function selectWeapon(s, index) {
  if (!Number.isInteger(index) || !s.player.owned[index]) return;
  s.player.weapon = index; s.events.push('weaponSwitch'); tell(s, WEAPONS[index].name.toUpperCase());
}
function hurtPlayer(s, damage = 1) {
  const p = s.player; if (p.invuln > 0 || p.dash > 0) return;
  if (damage <= 0) return;
  p.invuln = 1.1;
  if (p.armor > 0) { p.armor--; s.events.push('armorHit'); return }
  p.hp = Math.max(0, p.hp - damage); s.events.push('playerHit');
  if (p.hp <= 0) { p.armor = 0; s.over = true; s.active = false }
}
function healPlayer(s, amount) {
  const p = s.player, healed = Math.min(amount, p.maxHp - p.hp);
  if (healed <= 0) return false;
  p.hp += healed; s.events.push('heal'); tell(s, 'BOTIQUÍN · +' + healed + ' VIDA'); return true;
}
function useHealing(s) {
  const p = s.player;
  if (p.heals <= 0) { tell(s, 'NO TIENES CURACIONES'); return }
  if (p.hp >= p.maxHp) { tell(s, 'YA TIENES TODA LA VIDA'); return }
  p.heals--; healPlayer(s, 2);
}

function movePlayer(s, dx, dy, dt) {
  const p = s.player;
  if (p.dash > 0) {
    const len = Math.hypot(dx, dy);
    if (len) { p.dashX = dx / len; p.dashY = dy / len; p.lastMoveX = p.dashX; p.lastMoveY = p.dashY }
    dx = p.dashX; dy = p.dashY;
  }
  else {
    const len = Math.hypot(dx, dy); if (!len) return;
    dx /= len; dy /= len; p.lastMoveX = dx; p.lastMoveY = dy;
  }
  const speed = (p.dash > 0 ? 690 : PLAYER_WALK_SPEED) * (s.boost > 0 ? 1.25 : 1) * (s.autoAimActive ? AUTO_AIM_SPEED_MULTIPLIER : 1);
  const nx = clamp(p.x + dx * speed * dt, PLAYER_EDGE_RADIUS_X, WALK_BOUNDS.width - PLAYER_EDGE_RADIUS_X);
  const ny = clamp(p.y + dy * speed * dt, PLAYER_EDGE_RADIUS_Y, WALK_BOUNDS.height - PLAYER_EDGE_RADIUS_Y);
  const extendsPastRightEdge = nx > MAP.width - PLAYER_EDGE_RADIUS_X;
  const extendsPastBottomEdge = ny > MAP.height - PLAYER_EDGE_RADIUS_Y;
  if (!(extendsPastRightEdge && p.y > MAP.height - PLAYER_EDGE_RADIUS_Y) &&
    !blocked(nx, p.y + PLAYER_FOOT_OFFSET_Y, PLAYER_FOOT_COLLISION_RADIUS, s.world, 0, 0, WALK_BOUNDS.width, WALK_BOUNDS.height)) p.x = nx;
  if (!(p.x > MAP.width - PLAYER_EDGE_RADIUS_X && extendsPastBottomEdge) &&
    !blocked(p.x, ny + PLAYER_FOOT_OFFSET_Y, PLAYER_FOOT_COLLISION_RADIUS, s.world, 0, 0, WALK_BOUNDS.width, WALK_BOUNDS.height)) p.y = ny;
}
const ACTOR_SPATIAL_CELL_SIZE = 160, MAX_ACTOR_COLLISION_DISTANCE = actorRadius({ vehicleType: 'mech' }) * 2;
const actorCellKey = (x, y) => `${Math.floor(x / ACTOR_SPATIAL_CELL_SIZE)}:${Math.floor(y / ACTOR_SPATIAL_CELL_SIZE)}`;
function addActorToSpatialIndex(index, actor) {
  const key = actorCellKey(actor.x, actor.y), bucket = index.buckets.get(key) || [];
  bucket.push(actor); index.buckets.set(key, bucket); index.cellByActor.set(actor, key);
}
function createActorSpatialIndex(actors) {
  const index = { buckets: new Map(), cellByActor: new Map(), orderByActor: new Map(), active: new Set(actors) };
  actors.forEach((actor, order) => { index.orderByActor.set(actor, order); addActorToSpatialIndex(index, actor) });
  return index;
}
function actorsNear(s, x, y, radius) {
  const index = s.actorSpatialIndex;
  if (!index) return s.enemies;
  const minColumn = Math.floor((x - radius) / ACTOR_SPATIAL_CELL_SIZE), maxColumn = Math.floor((x + radius) / ACTOR_SPATIAL_CELL_SIZE);
  const minRow = Math.floor((y - radius) / ACTOR_SPATIAL_CELL_SIZE), maxRow = Math.floor((y + radius) / ACTOR_SPATIAL_CELL_SIZE), nearby = [];
  for (let row = minRow; row <= maxRow; row++)for (let column = minColumn; column <= maxColumn; column++) {
    for (const actor of index.buckets.get(`${column}:${row}`) || []) if (index.active.has(actor)) nearby.push(actor);
  }
  nearby.sort((a, b) => index.orderByActor.get(a) - index.orderByActor.get(b));
  return nearby;
}
function updateActorSpatialIndex(s, actor, oldX, oldY) {
  const index = s.actorSpatialIndex; if (!index) return;
  const oldKey = actorCellKey(oldX, oldY), newKey = actorCellKey(actor.x, actor.y);
  if (oldKey === newKey) return;
  const oldBucket = index.buckets.get(oldKey), oldIndex = oldBucket?.indexOf(actor) ?? -1;
  if (oldIndex >= 0) oldBucket.splice(oldIndex, 1);
  if (oldBucket && !oldBucket.length) index.buckets.delete(oldKey);
  addActorToSpatialIndex(index, actor);
}
function removeEnemy(s, actor) {
  const enemyIndex = s.enemies.indexOf(actor);
  if (enemyIndex < 0) return false;
  s.enemies.splice(enemyIndex, 1);
  const index = s.actorSpatialIndex;
  if (index) {
    index.active.delete(actor);
    const key = index.cellByActor.get(actor), bucket = index.buckets.get(key), bucketIndex = bucket?.indexOf(actor) ?? -1;
    if (bucketIndex >= 0) bucket.splice(bucketIndex, 1);
    if (bucket && !bucket.length) index.buckets.delete(key);
    index.cellByActor.delete(actor);
  }
  return true;
}
function moveActor(s, actor, dx, dy, speed, dt, radius) {
  const length = Math.hypot(dx, dy); if (!length) return;
  dx /= length; dy /= length;
  const airborne = Boolean(actor.airborne), classMatches = e => !actor.intangible && !e.intangible && actorGroup(e) === actorGroup(actor);
  let pushX = 0, pushY = 0;
  for (const other of actorsNear(s, actor.x, actor.y, MAX_ACTOR_COLLISION_DISTANCE)) {
    if (other === actor || !classMatches(other)) continue;
    const awayX = actor.x - other.x, awayY = actor.y - other.y, distance = Math.hypot(awayX, awayY) || .001, minDistance = actorRadius(actor) + actorRadius(other);
    if (distance < minDistance) {
      const strength = (minDistance - distance) / minDistance;
      if (distance < 1) { const order = index => s.actorSpatialIndex?.orderByActor.get(index) ?? s.enemies.indexOf(index), sign = order(actor) < order(other) ? -1 : 1; pushX += sign; pushY += .35 * sign }
      else { pushX += awayX / distance * strength; pushY += awayY / distance * strength }
    }
  }
  const options = [];
  options.push([dx, dy], [1, 0], [0, 1], [-1, 0], [0, -1], [.707, .707], [-.707, .707], [-.707, -.707], [.707, -.707]);
  options.sort((a, b) => (b[0] * dx + b[1] * dy) - (a[0] * dx + a[1] * dy));
  if (pushX || pushY) options.unshift([pushX, pushY]);
  for (const [ox, oy] of options) {
    const d = Math.hypot(ox, oy) || 1, nx = actor.x + ox / d * speed * dt, ny = actor.y + oy / d * speed * dt;
    const collidesWithActor = actorsNear(s, nx, ny, MAX_ACTOR_COLLISION_DISTANCE).some(other => {
      if (other === actor || !classMatches(other)) return false;
      const minimum = actorRadius(actor) + actorRadius(other), oldDistance = distance(actor, other), newDistance = Math.hypot(nx - other.x, ny - other.y);
      return newDistance < minimum && newDistance <= oldDistance;
    });
    if ((airborne || actor.intangible || !actorBlocked(actor, nx, ny, radius, s.world)) && !collidesWithActor) {
      const oldX = actor.x, oldY = actor.y; actor.x = nx; actor.y = ny; updateActorSpatialIndex(s, actor, oldX, oldY);
      const targetAngle = Math.atan2(dy, dx);
      actor.angle = actor.vehicleType ? rotateToward(actor.angle ?? targetAngle, targetAngle, ENEMY_SPRITE_TURN_RATE * dt) : targetAngle;
      return;
    }
  }
}
function navigationLamps(world, x1, y1, x2, y2, paddingX, paddingY) {
  if (!world.lampGrid) return world.lamps || [];
  const columns = Math.ceil(MAP.width / MAP.block), rows = Math.ceil(MAP.height / MAP.block);
  const minColumn = Math.max(0, Math.floor((Math.min(x1, x2) - paddingX) / MAP.block));
  const maxColumn = Math.min(columns - 1, Math.floor((Math.max(x1, x2) + paddingX) / MAP.block));
  const minRow = Math.max(0, Math.floor((Math.min(y1, y2) - paddingY) / MAP.block));
  const maxRow = Math.min(rows - 1, Math.floor((Math.max(y1, y2) + paddingY) / MAP.block));
  const candidates = [];
  for (let row = minRow; row <= maxRow; row++)for (let column = minColumn; column <= maxColumn; column++) {
    const lamps = world.lampGrid.get(row * columns + column);
    if (lamps) candidates.push(...lamps);
  }
  return candidates;
}
function lampNavigationBounds(lamp, paddingX, paddingY) {
  const halfWidth = LAMP_BASE_COLLISION_SIZE.width / 2 + paddingX, halfHeight = LAMP_BASE_COLLISION_SIZE.height / 2 + paddingY;
  return { left: lamp.x - halfWidth, top: lamp.baseY - halfHeight, right: lamp.x + halfWidth, bottom: lamp.baseY + halfHeight };
}
function segmentIntersectsBounds(x1, y1, x2, y2, bounds) {
  return segmentIntersectsBuilding(x1, y1, x2, y2, { buildings: [{ collisionBounds: bounds }] });
}
function actorPathBlocked(actor, x1, y1, x2, y2, radius, world) {
  const pedestrian = isPedestrianActor(actor), pathRadius = radius + (pedestrian ? 14 : 0), verticalOffset = pedestrian ? PLAYER_FOOT_OFFSET_Y : 0;
  const startY = y1 + verticalOffset, goalY = y2 + verticalOffset;
  if (segmentIntersectsBuilding(x1, startY, x2, goalY, world, pathRadius)) return true;
  const paddingX = pedestrian ? 14 : 0, paddingY = pedestrian ? 35 : 0;
  return navigationLamps(world, x1, startY, x2, goalY, paddingX, paddingY)
    .some(lamp => segmentIntersectsBounds(x1, startY, x2, goalY, lampNavigationBounds(lamp, paddingX, paddingY)));
}
function findActorDetour(s, actor, targetX, targetY, radius) {
  const pedestrian = isPedestrianActor(actor), verticalOffset = pedestrian ? PLAYER_FOOT_OFFSET_Y : 0;
  const pathRadius = radius + (pedestrian ? 14 : 0), startY = actor.y + verticalOffset, goalY = targetY + verticalOffset;
  const obstacles = [];
  for (const building of s.world.buildings) {
    if (segmentIntersectsBuilding(actor.x, startY, targetX, goalY, { buildings: [building] }, pathRadius)) {
      obstacles.push(building.collisionBounds || { left: building.x, top: building.y, right: building.x + building.w, bottom: building.y + building.h });
    }
  }
  const paddingX = pedestrian ? 14 : 0, paddingY = pedestrian ? 35 : 0;
  for (const lamp of navigationLamps(s.world, actor.x, startY, targetX, goalY, paddingX, paddingY)) {
    const bounds = lampNavigationBounds(lamp, paddingX, paddingY);
    if (segmentIntersectsBounds(actor.x, startY, targetX, goalY, bounds)) obstacles.push(bounds);
  }
  if (!obstacles.length) return null;

  let best = null, bestScore = Infinity;
  for (const bounds of obstacles) {
    const margin = pathRadius + 12;
    const corners = [
      { x: bounds.left - margin, y: bounds.top - margin - verticalOffset },
      { x: bounds.right + margin, y: bounds.top - margin - verticalOffset },
      { x: bounds.left - margin, y: bounds.bottom + margin - verticalOffset },
      { x: bounds.right + margin, y: bounds.bottom + margin - verticalOffset }
    ];
    for (const point of corners) {
      if (actor.detourVisited?.some(visited => distance(point, visited) < 28)) continue;
      if (actorBlocked(actor, point.x, point.y, radius, s.world) ||
          actorPathBlocked(actor, actor.x, actor.y, point.x, point.y, radius, s.world)) continue;
      const reachesGoal = !actorPathBlocked(actor, point.x, point.y, targetX, targetY, radius, s.world);
      const score = distance(actor, point) + distance(point, { x: targetX, y: targetY }) - (reachesGoal ? 1000 : 0);
      if (score < bestScore) { best = point; bestScore = score }
    }
  }
  return best;
}
function moveActorToward(s, actor, targetX, targetY, speed, dt, radius) {
  const directPathBlocked = actorPathBlocked(actor, actor.x, actor.y, targetX, targetY, radius, s.world);
  if (!directPathBlocked) { actor.detourTarget = null; actor.detourVisited = [] }
  else {
    actor.detourVisited ||= [];
    if (actor.detourTarget && distance(actor, actor.detourTarget) < Math.max(2, speed * dt * 1.5)) {
      actor.detourVisited.push(actor.detourTarget);
      actor.detourTarget = null;
    }
  }
  if (directPathBlocked && (!actor.detourTarget || actorBlocked(actor, actor.detourTarget.x, actor.detourTarget.y, radius, s.world))) {
    actor.detourTarget = findActorDetour(s, actor, targetX, targetY, radius);
  }
  const target = actor.detourTarget || { x: targetX, y: targetY };
  moveActor(s, actor, target.x - actor.x, target.y - actor.y, speed, dt, radius);
}
function updateAutoAim(s, input) {
  const p = s.player, view = s.camera || p;
  const aimLength = Math.hypot(input.aimX || 0, input.aimY || 0);
  if (aimLength) { p.fx = input.aimX / aimLength; p.fy = input.aimY / aimLength }
  if (!s.autoAimActive) {
    s.autoAimTarget = null;
    return;
  }
  let target = null, targetDistance = Infinity;
  for (const enemy of s.enemies) {
    if (enemy.hide || enemy.emerging > 0 || Math.abs(enemy.x - view.x) > s.viewport.width / 2 || Math.abs(enemy.y - view.y) > s.viewport.height / 2) continue;
    const candidateDistance = distance(p, enemy);
    if (candidateDistance < targetDistance) { target = enemy; targetDistance = candidateDistance }
  }
  s.autoAimTarget = target;
  if (target) { const targetDistance = distance(p, target) || 1; p.fx = (target.x - p.x) / targetDistance; p.fy = (target.y - p.y) / targetDistance }
  else {
    const aimLength = Math.hypot(input.aimX || 0, input.aimY || 0);
    if (aimLength) { p.fx = input.aimX / aimLength; p.fy = input.aimY / aimLength }
  }
}

export function stepGame(s, input, dt) {
  if (!s.active || s.paused || s.over) return;
  s.events.length = 0;
  if (s.focusRequiresRelease && !input.focus) s.focusRequiresRelease = false;
  s.autoAimActive = Boolean(input.autoAim);
  const p = s.player, realDt = dt, focusBefore = p.focus, focusActive = Boolean(input.focus) && !s.focusRequiresRelease && p.focus > 0;
  if (focusActive) {
    p.focus = Math.max(0, p.focus - realDt * FOCUS_DRAIN_RATE);
  }
  s.focusActive = focusActive && p.focus > 0;
  s.realityFlashTimer = Math.max(0, s.realityFlashTimer - realDt);
  if (s.focusActive && s.realityFlashTrigger === null) {
    s.realityFlashTrigger = Math.random() < REALITY_FLASH_CHANCE ? .01 + Math.random() * (FOCUS_METER_MAX - .01) : -1;
  }
  const realityFlashSpentBefore = s.realityFlashSpent, realityFocusSpent = focusActive ? focusBefore - p.focus : 0;
  const totalRealityFlashSpent = realityFlashSpentBefore + realityFocusSpent;
  const focusNeededForFullRealityFlash = REALITY_FLASH_DURATION * FOCUS_DRAIN_RATE;
  if (s.focusActive && p.focus >= focusNeededForFullRealityFlash && s.realityFlashTrigger >= 0 && realityFlashSpentBefore < s.realityFlashTrigger && totalRealityFlashSpent >= s.realityFlashTrigger &&
    realityFlashHasEnoughVisibleChildren(s.enemies, s.camera || p, s.viewport)) {
    s.realityFlashTimer = REALITY_FLASH_DURATION; s.realityFlashDuration = REALITY_FLASH_DURATION; s.events.push('realityFlashGlitch');
  }
  s.realityFlashSpent = totalRealityFlashSpent;
  if (s.realityFlashSpent >= FOCUS_METER_MAX - 1e-8) { s.realityFlashSpent = Math.max(0, s.realityFlashSpent - FOCUS_METER_MAX); s.realityFlashTrigger = null }
  s.realityFlashActive = s.focusActive && s.realityFlashTimer > 0;
  const worldDt = realDt * (s.focusActive ? FOCUS_TIME_SCALE : 1);
  s.worldTime += worldDt;
  s.elapsed += worldDt; s.ufoRespawnTimer = Math.max(0, s.ufoRespawnTimer - worldDt);
  p.attackWait = Math.max(0, p.attackWait - realDt); p.attackAnim = Math.max(0, p.attackAnim - realDt); p.dash = Math.max(0, p.dash - realDt); p.invuln = Math.max(0, p.invuln - realDt); p.hitFlash = Math.max(0, p.hitFlash - realDt);
  p.energySpentThisStep = false;
  s.boost = Math.max(0, s.boost - worldDt); s.toastTime = Math.max(0, s.toastTime - realDt);
  updateAutoAim(s, input);
  const previousPlayerX = p.x, previousPlayerY = p.y;
  movePlayer(s, input.dx, input.dy, realDt);
  if (Math.hypot(p.x - previousPlayerX, p.y - previousPlayerY) > .4) p.hasMoved = true;
  if (!input.attack) { s.laserTriggerHeld = false; s.flameTriggerHeld = false }
  const attackPressed = Boolean(input.attack), attackJustPressed = attackPressed && !p.attackButtonHeld;
  p.attackButtonHeld = attackPressed;
  if (attackPressed) {
    if (p.weapon <= 1) { if (attackJustPressed) attack(s) }
    else if (p.weapon === 7) { if (!s.playerLaserBeam && !s.laserTriggerHeld && p.attackWait <= 0) { attack(s); s.laserTriggerHeld = true } }
    else if (p.weapon === 8) { if (!s.playerFlame && !s.flameTriggerHeld && p.attackWait <= 0) { attack(s); s.flameTriggerHeld = true } }
    else attack(s);
  }
  if (input.dash) dash(s); if (input.candy) useCandy(s); if (input.wave) useUfoWave(s);
  if (input.swap) cycleWeapon(s, input.swap); if (input.weapon !== undefined) selectWeapon(s, input.weapon);
  if (input.heal) useHealing(s);
  if (s.playerLaserBeam && (!input.attack || p.weapon !== 7)) {
    const beamIndex = s.shots.indexOf(s.playerLaserBeam); if (beamIndex !== -1) s.shots.splice(beamIndex, 1);
    s.playerLaserBeam = null; if (!input.attack && p.weapon === 7) p.attackWait = 0;
  }
  if (s.playerFlame && (!input.attack || p.weapon !== 8)) {
    const flameIndex = s.flames.indexOf(s.playerFlame); if (flameIndex !== -1) s.flames.splice(flameIndex, 1);
    s.playerFlame = null;
  }
  if (!p.energySpentThisStep) {
    if (p.energyRegenDelay > 0) p.energyRegenDelay = Math.max(0, p.energyRegenDelay - realDt);
    else p.energy = clamp(p.energy + realDt * (s.boost > 0 ? 40 : 15), 0, 100);
  }

  if (!s.testMode) {
    if (s.enemies.filter(e => e.kind === 'kid').length < Math.max(2, 7 - Math.floor(s.kills / 3)) && Math.random() < worldDt * .65)
      s.enemies.push(makeKid(p, s.world));
    updateCityPatrols(s, worldDt);
  }
  s.actorSpatialIndex = createActorSpatialIndex(s.enemies);
  const pressure = s.testMode ? 1 : 1 + Math.min(.25, Math.log1p(s.elapsed / 120) * .06 + p.score / 90000);
  for (const e of [...s.enemies]) {
    if (e.spawnProtection > 0) e.spawnProtection = Math.max(0, e.spawnProtection - worldDt);
    const d = distance(e, p) || 1, dx = (p.x - e.x) / d, dy = (p.y - e.y) / d, enemySpeed = e.kind === 'cop' || e.kind === 'alien' ? e.speed * pressure : e.speed; e.cool -= worldDt; e.contactCool = Math.max(0, (e.contactCool ?? 0) - worldDt);
    if (e.kind === 'cop' && s.alerted) {
      const pursuing = shouldPursuePolice(e.pursuing, d);
      if (e.pursuing && !pursuing && !e.isPatrol) assignPatrolBlock(s, e);
      else e.pursuing = pursuing;
    }
    if (e.kind === 'kid') {
      if (d < actorRadius(e) + PLAYER_COLLISION_RADIUS) p.hitFlash = .2;
      e.emerging = Math.max(0, e.emerging - worldDt);
      if (s.alerted) e.goingHome = true;
      if (e.goingHome) {
        const hx = e.homeX - e.x, hy = e.homeY - e.y, homeDistance = Math.hypot(hx, hy);
        if (homeDistance < 16) { removeEnemy(s, e); continue }
        moveActorToward(s, e, e.homeX, e.homeY, e.speed * 1.35, worldDt, 9);
      } else if (e.waitingAtHouse) {
        e.houseWait -= worldDt;
        if (e.houseWait <= 0) {
          e.previousBuilding = e.visitBuilding; e.visitBuilding = nextKidBuilding(s.world, e.visitBuilding, e.previousBuilding);
          const nextExit = buildingExit(e.visitBuilding); e.visitX = nextExit.x; e.visitY = nextExit.y; e.waitingAtHouse = false;
        }
      } else {
        const houseDx = e.visitX - e.x, houseDy = e.visitY - e.y, visitDistance = Math.hypot(houseDx, houseDy);
        if (visitDistance < 16) { e.waitingAtHouse = true; e.houseWait = 2 + Math.random() * 3 }
        else moveActorToward(s, e, e.visitX, e.visitY, e.speed, worldDt, 9);
      }
    } else if (e.vehicleType === 'ufo') {
      e.dashTimer -= worldDt;
      if (e.dashTimer <= 0) {
        e.dashing = !e.dashing;
        if (e.dashing) {
          const angle = Math.random() * Math.PI * 2, range = UFO_DASH_RANGE_MIN + Math.random() * UFO_DASH_RANGE_SPAN;
          e.dashTargetX = clamp(p.x + Math.cos(angle) * range, 40, WALK_BOUNDS.width - 40);
          e.dashTargetY = clamp(p.y + Math.sin(angle) * range, 40, WALK_BOUNDS.height - 40);
          e.dashTimer = UFO_DASH_DURATION_MIN + Math.random() * UFO_DASH_DURATION_SPAN;
        } else e.dashTimer = .28 + Math.random() * .42;
      }
      if (e.dashing) {
        const tx = e.dashTargetX - e.x, ty = e.dashTargetY - e.y;
        if (Math.hypot(tx, ty) < 18) { e.dashing = false; e.dashTimer = .28 + Math.random() * .42 }
        else moveActor(s, e, tx, ty, enemySpeed * UFO_DASH_SPEED_MULTIPLIER, worldDt, 25);
      }
      if (e.windup > 0) {
        e.windup -= worldDt;
        if (e.windup <= 0) {
          const maxRadius = Math.max(Math.hypot(e.x, e.y), Math.hypot(WALK_BOUNDS.width - e.x, e.y), Math.hypot(e.x, WALK_BOUNDS.height - e.y), Math.hypot(WALK_BOUNDS.width - e.x, WALK_BOUNDS.height - e.y));
          s.shots.push({ x: e.x, y: e.y, vx: 0, vy: 0, angle: e.angle, owner: 'ufo', source: e, damage: e.shotDamage, projectileType: 'ufoWave', radius: 0, maxRadius, expansionSpeed: UFO_WAVE_SPEED, hitPlayer: false, hitEnemies: new Set() });
          s.events.push('ufoWave');
        }
      } else if (d < 720 && e.cool <= 0) {
        e.attackMode = 'wave'; e.dashing = false; e.dashTimer = .55; e.windup = .62; e.cool = e.fireRate / pressure;
        s.events.push('ufoWaveCharge');
      }
    } else if (e.rankId === 'alienTroop') {
      if (d > 145) moveActorToward(s, e, p.x, p.y, enemySpeed, worldDt, actorRadius(e));
      e.angle = rotateToward(e.angle, Math.atan2(dy, dx), ENEMY_SPRITE_TURN_RATE * worldDt);
      if (d < 480 && e.cool <= 0) {
        const speed = e.shotSpeed;
        s.shots.push({ x: e.x, y: e.y, vx: dx * speed, vy: dy * speed, speed, turnRate: ALIEN_PROJECTILE_TURN_RATE, owner: 'alien', damage: e.shotDamage, projectileType: 'alienBolt', remainingTime: ALIEN_PROJECTILE_LIFETIME });
        e.cool = e.fireRate / pressure; s.events.push('alienShot');
      }
    } else if (e.kind === 'specter') {
      e.emerging = Math.max(0, e.emerging - worldDt);
      if (e.emerging <= 0) {
        if (d > 24) moveActor(s, e, dx, dy, e.speed, worldDt, 13);
        if (d < 35 && e.contactCool <= 0) { hurtPlayer(s, e.contactDamage); e.contactCool = 1.1 }
      }
    } else if (e.isPatrol && !e.pursuing) {
      if (!e.patrolTarget || distance(e, e.patrolTarget) < 48 || e.patrolWait > 1.5) { e.patrolTarget = patrolWaypoint(s, e); e.patrolWait = 0 }
      const oldX = e.x, oldY = e.y;
      moveActorToward(s, e, e.patrolTarget.x, e.patrolTarget.y, enemySpeed, worldDt, actorRadius(e));
      if (Math.hypot(e.x - oldX, e.y - oldY) < .1) e.patrolWait += worldDt;
      else e.patrolWait = Math.max(0, e.patrolWait - worldDt);
    } else {
      if (e.airborne) {
        const previousAngle = e.angle ?? Math.atan2(dy, dx), crowded = actorsNear(s, e.x, e.y, MAX_ACTOR_COLLISION_DISTANCE).some(other => other !== e && actorsCrowded(e, other));
        if (d > 210 || crowded) moveActor(s, e, dx, dy, enemySpeed, worldDt, 22);
        e.angle = rotateToward(previousAngle, Math.atan2(dy, dx), 2.4 * worldDt);
        if (e.windup > 0) {
          e.windup -= worldDt;
          if (e.windup <= 0) {
            const tx = e.targetX - e.x, ty = e.targetY - e.y, len = Math.hypot(tx, ty) || 1;
            s.shots.push({ x: e.x, y: e.y, vx: tx / len * 330, vy: ty / len * 330, owner: 'cop', damage: 2, projectileType: 'enemyRocket', explosionRadius: 58, remainingRange: len });
            e.cool = (e.fireRate + Math.random() * .25) / pressure + .72; s.events.push('helicopterRocket');
          }
        }
        if (d < 620 && e.cool <= 0 && e.windup <= 0) {
          e.helicopterShotCount++;
          if (e.helicopterShotCount % 3 === 0) {
            e.targetX = p.x; e.targetY = p.y; e.windup = 1.2; s.events.push('helicopterLock');
          } else {
            fireEnemyWeapon(s, e, dx, dy, pressure); e.cool += .72;
          }
        }
      } else if (e.vehicleType === 'mech') {
        if (d > 38 || actorsNear(s, e.x, e.y, MAX_ACTOR_COLLISION_DISTANCE).some(other => other !== e && actorsCrowded(e, other))) moveActorToward(s, e, p.x, p.y, enemySpeed, worldDt, 38);
        if (e.windup > 0) {
          if (e.windup > MECH_LASER_LOCK_TIME) {
            const tx = p.x - e.targetX, ty = p.y - e.targetY, targetDistance = Math.hypot(tx, ty) || 1;
            const trackingStep = Math.min(targetDistance, MECH_LASER_TRACK_SPEED * worldDt);
            e.targetX += tx / targetDistance * trackingStep; e.targetY += ty / targetDistance * trackingStep;
          }
          e.windup -= worldDt;
          if (e.windup <= 0) {
            const tx = e.targetX - e.x, ty = e.targetY - e.y, len = Math.hypot(tx, ty) || 1, dx = tx / len, dy = ty / len;
      s.shots.push({ x: e.x, y: e.y, vx: dx, vy: dy, beamLength: buildingLimitedBeamLength(e.x, e.y, dx, dy, rayLengthToWorldEdge(e.x, e.y, dx, dy), s.world), beamDistance: 0, beamFilled: false, remainingTime: LASER_BEAM_DURATION, owner: 'cop', damage: e.shotDamage, projectileType: 'laser', sourceActor: e, hitTargets: new Set(), collidesWithBuildings: true });
            e.cool = e.fireRate / pressure; s.events.push('laserShot');
          }
        } else if (d >= 70 && d < 900 && e.cool <= 0) { e.targetX = p.x; e.targetY = p.y; e.windup = .9; s.events.push('laserCharge') }
        if (d < 52 && e.contactCool <= 0) { hurtPlayer(s, e.contactDamage); e.contactCool = .85 }
      } else {
        const r = e.vehicleType === 'tank' ? 27 : e.vehicleType ? 21 : 12;
        const weaponRange = e.weaponIndex === 2 ? 340 : e.weaponIndex === 3 ? 195 : e.weaponIndex === 6 ? 420 : e.weaponIndex === 8 ? 155 : 430;
        if (d > 36 || actorsNear(s, e.x, e.y, MAX_ACTOR_COLLISION_DISTANCE).some(other => other !== e && actorsCrowded(e, other))) moveActorToward(s, e, p.x, p.y, enemySpeed, worldDt, r);
        if (d < 52 && e.contactCool <= 0) { hurtPlayer(s, e.contactDamage); e.contactCool = .85 }
        if (d < weaponRange && e.cool <= 0) fireEnemyWeapon(s, e, dx, dy, pressure);
      }
    }
  }

  s.actorSpatialIndex = null;
  for (let i = s.shots.length - 1; i >= 0; i--) {
    const b = s.shots[i];
    if (b.projectileType === 'ufoWave') {
      const previousRadius = b.radius; b.radius = Math.min(b.maxRadius, b.radius + b.expansionSpeed * worldDt);
      if (b.owner === 'ufo') {
        const playerDistance = distance(p, b);
        if (!b.hitPlayer && playerDistance + PLAYER_COLLISION_RADIUS >= previousRadius && playerDistance - PLAYER_COLLISION_RADIUS <= b.radius) {
          b.hitPlayer = true;
          if (p.dash <= 0) hurtPlayer(s, b.damage);
        }
      }
      for (const target of [...s.enemies]) {
        if (target === b.source || b.hitEnemies.has(target) || (b.owner === 'ufo' && target.kind === 'kid')) continue;
        const targetDistance = distance(target, b), radius = actorRadius(target);
        if (targetDistance + radius < previousRadius || targetDistance - radius > b.radius) continue;
        b.hitEnemies.add(target);
        if (b.owner === 'player') hitEnemy(s, target, b.damage);
      }
      if (b.radius >= b.maxRadius) s.shots.splice(i, 1);
      continue;
    }
    if (b.projectileType === 'laser' && b.continuous && b.owner === 'player') {
      if (!input.attack || p.weapon !== 7) { s.shots.splice(i, 1); s.playerLaserBeam = null; continue }
      b.x = p.x + p.fx * 22; b.y = p.y + p.fy * 22; b.vx = p.fx; b.vy = p.fy;
      b.beamLength = buildingLimitedBeamLength(b.x, b.y, b.vx, b.vy, rayLengthToWorldEdge(b.x, b.y, b.vx, b.vy), s.world);
      advanceLaserBeam(b, realDt); b.elapsed += realDt; b.ammoTimer -= realDt;
      let exhausted = false;
      while (b.ammoTimer <= 0) {
        if (p.ammo[7] <= 0) { s.shots.splice(i, 1); s.playerLaserBeam = null; exhausted = true; break }
        p.ammo[7]--; b.ammoTimer += LASER_AMMO_INTERVAL;
      }
      if (exhausted) continue;
      const beamLength = visibleLaserLength(b);
      for (const target of [...s.enemies]) {
        if (target.intangible) continue;
        const nextHit = b.targetCooldowns.get(target);
        if (nextHit !== undefined && b.elapsed < nextHit) continue;
        if (segmentDistance(target.x, target.y, b.x, b.y, b.x + b.vx * beamLength, b.y + b.vy * beamLength) < 26) {
          b.targetCooldowns.set(target, b.elapsed + WEAPONS[7].rate); hitEnemy(s, target, b.damage);
        }
      }
      continue;
    }
    if (b.projectileType === 'laser' && b.beamLength !== undefined) {
      const beamDt = b.owner === 'player' ? realDt : worldDt;
      if (b.sourceActor) {
        b.x = b.sourceActor.x; b.y = b.sourceActor.y;
        const maxLength = rayLengthToWorldEdge(b.x, b.y, b.vx, b.vy);
        b.beamLength = b.collidesWithBuildings ? buildingLimitedBeamLength(b.x, b.y, b.vx, b.vy, maxLength, s.world) : maxLength;
      }
      b.remainingTime -= beamDt; advanceLaserBeam(b, beamDt);
      const beamLength = visibleLaserLength(b), endX = b.x + b.vx * beamLength, endY = b.y + b.vy * beamLength;
      if (b.owner === 'cop') {
        if (segmentDistance(p.x, p.y, b.x, b.y, endX, endY) < 22) hurtPlayer(s, b.damage);
      } else {
        for (const target of [...s.enemies]) {
          if (target.intangible || b.hitTargets.has(target)) continue;
          if (segmentDistance(target.x, target.y, b.x, b.y, endX, endY) < 26) { b.hitTargets.add(target); hitEnemy(s, target, b.damage) }
        }
      }
      if (b.remainingTime <= 0) s.shots.splice(i, 1);
      continue;
    }
    const shotDt = b.owner === 'player' ? realDt : worldDt, oldX = b.x, oldY = b.y;
    if (b.remainingTime !== undefined) { b.remainingTime -= shotDt; if (b.remainingTime <= 0) { s.shots.splice(i, 1); continue } }
    if (b.projectileType === 'alienBolt') {
      const targetAngle = Math.atan2(p.y - b.y, p.x - b.x), currentAngle = Math.atan2(b.vy, b.vx), angle = rotateToward(currentAngle, targetAngle, b.turnRate * shotDt);
      b.vx = Math.cos(angle) * b.speed; b.vy = Math.sin(angle) * b.speed;
    }
    b.x += b.vx * shotDt; b.y += b.vy * shotDt;
    if (b.collidesWithBuildings) {
      const impact = buildingImpactPoint(oldX, oldY, b.x, b.y, s.world, 2);
      if (impact) {
        if (b.explosionRadius) explode(s, impact.x, impact.y, b.explosionRadius, b.damage, b.owner === 'player' ? 'player' : 'cop');
        s.shots.splice(i, 1); continue;
      }
    }
    if (b.remainingRange !== undefined) { b.remainingRange -= Math.hypot(b.vx, b.vy) * shotDt; if (b.remainingRange <= 0) { if (b.explosionRadius) explode(s, b.x, b.y, b.explosionRadius, b.damage, b.owner === 'player' ? 'player' : 'cop'); s.shots.splice(i, 1); continue } }
    if (b.projectileType === 'grenade') { b.fuse -= shotDt; if (b.fuse <= 0) { explode(s, b.x, b.y, b.explosionRadius, b.damage); s.shots.splice(i, 1); continue } }
    if (b.x < 0 || b.y < 0 || b.x > WALK_BOUNDS.width || b.y > WALK_BOUNDS.height) { if (b.explosionRadius) explode(s, b.x, b.y, b.explosionRadius, b.damage, b.owner === 'player' ? 'player' : 'cop'); s.shots.splice(i, 1); continue }
    if (b.owner === 'player') {
      const hitRadius = b.projectileType === 'laser' ? 26 : 20;
      const e = s.enemies.find(q => !q.intangible && (b.projectileType === 'laser' ? segmentDistance(q.x, q.y, oldX, oldY, b.x, b.y) < hitRadius : distance(q, b) < hitRadius));
      if (e) { if (b.explosionRadius) explode(s, b.x, b.y, b.explosionRadius, b.damage); else hitEnemy(s, e, b.damage); s.shots.splice(i, 1) }
    } else if (segmentDistance(p.x, p.y, oldX, oldY, b.x, b.y) < (b.projectileType === 'enemyRocket' ? 30 : 22)) {
      if (b.explosionRadius) explode(s, b.x, b.y, b.explosionRadius, b.damage, 'cop'); else hurtPlayer(s, b.damage);
      s.shots.splice(i, 1);
    }
  }
  updateAutoAim(s, input);
  for (let i = s.drops.length - 1; i >= 0; i--) {
    const d = s.drops[i]; d.life -= worldDt; d.bob += worldDt * 3;
    if (d.life <= 0) { s.drops.splice(i, 1); continue }
    const inPickupRange = distance(d, p) < 27;
    if (d.type === 'vest' && !inPickupRange) d.fullArmorFeedbackSent = false;
    if (d.type === 'focusCandy' && !inPickupRange) d.fullFocusFeedbackSent = false;
    if (inPickupRange) {
      if (d.type === 'vest' && p.armor >= VEST_DURABILITY) {
        if (!d.fullArmorFeedbackSent) { s.events.push('armorFull'); d.fullArmorFeedbackSent = true }
        continue;
      }
      if (d.type === 'candy') { p.candy++; s.events.push('candyPickup'); tell(s, 'DULCE GUARDADO') }
      else if (d.type === 'waveCharge') { p.ufoWaves++; s.events.push('ufoWavePickup'); tell(s, 'ONDA EXPANSIVA GUARDADA · R PARA USAR') }
      else if (d.type === 'focusCandy') {
        const activeCharge = Math.min(FOCUS_CANDY_CHARGE, FOCUS_METER_MAX - p.focus);
        p.focus += activeCharge;
        if (activeCharge > 0 && !s.focusActive) s.focusRequiresRelease = true;
        if (activeCharge <= 0) {
          if (!d.fullFocusFeedbackSent) { s.events.push('focusFull'); d.fullFocusFeedbackSent = true }
          continue;
        }
        s.events.push('focusCandyPickup');
        tell(s, activeCharge > 0 ? 'DULCE ESPECIAL · ULTRA INSTINTO +' + activeCharge : 'ULTRA INSTINTO AL MÁXIMO');
      }
      else if (d.type === 'medkit') { p.heals++; s.events.push('medkitPickup'); tell(s, 'CURACIÓN GUARDADA · +2 CORAZONES') }
      else if (d.type === 'vest') { p.armor = VEST_DURABILITY; s.events.push('vestPickup'); tell(s, 'CHALECO RECOGIDO · 3 IMPACTOS PROTEGIDOS') }
      else if (d.type === 'ammo') { p.ammo[d.weaponIndex] += d.amount; s.events.push('ammoPickup') }
      else {
        const index = ({ knife: 1, pistol: 2, shotgun: 3, bazooka: 4, grenade: 5, machinegun: 6, laser: LASER_WEAPON_INDEX, flamethrower: 8 })[d.type] ?? 3;
        const amount = d.amount ?? [0, 0, 8, 5, 3, 2, 30, LASER_WEAPON_AMMO, FLAMETHROWER_AMMO_AMOUNT][index]; p.owned[index] = true; p.ammo[index] += amount; s.events.push('weaponPickup');
        tell(s, 'ARMA RECOGIDA: ' + WEAPONS[index].name.toUpperCase() + (WEAPONS[index].kind === 'melee' ? '' : ' · ' + p.ammo[index] + ' CARGAS'))
      }
      s.drops.splice(i, 1);
    }
  }
  advanceFlames(s, realDt, worldDt);
  for (let i = s.particles.length - 1; i >= 0; i--) { const q = s.particles[i]; q.x += q.vx * worldDt; q.y += q.vy * worldDt; q.life -= worldDt; if (q.life <= 0) s.particles.splice(i, 1) }
}

export function startGame(s, { testMode = false } = {}) {
  const w = s.world;
  s.active = true; s.paused = false; s.over = false; s.testMode = Boolean(testMode); s.elapsed = 0; s.worldTime = 0; s.focusActive = false; s.focusRequiresRelease = false; s.realityFlashSpent = 0; s.realityFlashTrigger = null; s.realityFlashTimer = 0; s.realityFlashDuration = 0; s.realityFlashActive = false; s.realityFlashKids = null; s.autoAimActive = false; s.autoAimTarget = null; s.actorSpatialIndex = null; s.kills = 0; s.alerted = false; s.nextReinforcementScore = REINFORCEMENT_SCORE_STEP; s.policeSpawned = 0; s.helicoptersSpawned = 0; s.mechsSpawned = 0; s.ufosSpawned = 0; s.spectersSpawned = 0; s.ufoRespawnTimer = 0; s.patrolSpawnTimer = 0;
  s.enemies.length = 0; s.drops.length = 0; s.shots.length = 0; s.flames.length = 0; s.playerLaserBeam = null; s.playerFlame = null; s.laserTriggerHeld = false; s.flameTriggerHeld = false; s.particles.length = 0; s.boost = 0; s.camera = null;
  s.player = {
    x: MAP.width / 2, y: MAP.height / 2, hp: 5, maxHp: 5, energy: 100, energySpentThisStep: false, energyRegenDelay: 0, candy: testMode ? TEST_CONSUMABLE_COUNT : 0, focus: testMode ? FOCUS_METER_MAX : 0, ufoWaves: testMode ? TEST_CONSUMABLE_COUNT : 0, armor: testMode ? VEST_DURABILITY : 0, heals: testMode ? TEST_CONSUMABLE_COUNT : 0, score: 0, weapon: 0,
    owned: testMode ? Array(WEAPONS.length).fill(true) : [true, false, false, false, false, false, false, false, false],
    ammo: testMode ? WEAPONS.map((_, index) => index < 2 ? 0 : 99) : Array(WEAPONS.length).fill(0),
    fx: 0, fy: 1, lastMoveX: 0, lastMoveY: 1, dashX: 0, dashY: 1, attackWait: 0, attackAnim: 0, attackDuration: .16, attackWeapon: 0, dash: 0, invuln: 0, hitFlash: 0
  };
  if (testMode) return;
  const buildingsByBlock = new Map();
  for (const building of w.buildings) {
    const key = building.blockX + ':' + building.blockY;
    if (!buildingsByBlock.has(key)) buildingsByBlock.set(key, []);
    buildingsByBlock.get(key).push(building);
  }
  for (const buildings of buildingsByBlock.values()) {
    const firstBuilding = Math.floor(Math.random() * buildings.length), groupRoll = Math.random();
    const groupCount = Math.min(buildings.length, groupRoll < .5 ? 1 : groupRoll < .85 ? 2 : 3);
    for (let groupIndex = 0; groupIndex < groupCount; groupIndex++) {
      const building = buildings[(firstBuilding + groupIndex) % buildings.length], rotation = Math.random() * Math.PI * 2;
      const homeBuilding = chooseKidHomeBuilding(w, building);
      const sizeRoll = Math.random(), groupSize = sizeRoll < .03 ? 1 : sizeRoll < .45 ? 2 : 3;
      const monsterVariants = createKidMonsterVariants(groupSize);
      for (let i = 0; i < groupSize; i++) {
        const angle = rotation + i * Math.PI * 2 / groupSize, offset = { x: Math.cos(angle) * 14, y: Math.sin(angle) * 14 };
        s.enemies.push(makeKid(s.player, w, 0, 0, building, offset, homeBuilding, monsterVariants[i]));
      }
    }
  }
  const patrolSectors = Array.from({ length: CITY_PATROL_COLUMNS * CITY_PATROL_ROWS }, (_, index) => index);
  for (let i = patrolSectors.length - 1; i > 0; i--) { const j = Math.floor(Math.random() * (i + 1));[patrolSectors[i], patrolSectors[j]] = [patrolSectors[j], patrolSectors[i]] }
  for (const sector of patrolSectors.slice(0, INITIAL_CITY_PATROL_COUNT))
    spawnCityPatrol(s, sector % CITY_PATROL_COLUMNS, Math.floor(sector / CITY_PATROL_COLUMNS));
}
export function returnToMenu(s) {
  startGame(s, { testMode: true });
  s.active = false;
  s.testMode = false;
  Object.assign(s.player, {
    hp: 5, maxHp: 5, energy: 100, candy: 0, focus: 0, ufoWaves: 0, armor: 0, heals: 0, score: 0, weapon: 0,
    owned: [true, false, false, false, false, false, false, false, false], ammo: Array(WEAPONS.length).fill(0)
  });
  for (let i = 0; i < 6; i++) s.enemies.push(makeKid(s.player, s.world, 90, 420));
}
export { WEAPONS, CANDY_BOOST_DURATION, FOCUS_METER_MAX, TEST_ENEMIES };
