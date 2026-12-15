--Voltaic Gauge (rework pass 1)
--need feedback before i move forward with networking and polish
local sprite = Sprite.new("VoltaicGauge", path.combine(PATH, "Sprites/Items/voltaicGauge.png"), 1, 17, 15)

local gauge = Item.new("voltaicGauge")
gauge:set_sprite(sprite)
gauge:set_tier(ItemTier.UNCOMMON)
gauge.loot_tags = Item.LootTag.CATEGORY_UTILITY + Item.LootTag.CATEGORY_HEALING

local vColor = Color.from_hex(0x5bc282)

ItemLog.new_from_item(gauge)

local orb = Object.new("voltOrb")
orb.obj_sprite = gm.constants.sEfExp2

--old effect closer to ss1
-- Callback.add(orb.on_create, function(self)
	-- self.target = -4
	-- self.speed = 0
	-- self.gravity = 0.1
	-- self.vspeed = 0
	-- self.hspeed = 0
	-- self.image_speed = 0.18
	-- self.image_blend = vColor
	
	-- local data = Instance.get_data(self)
	-- data.pickup_timer = 15 --cooldown that won't allow pickup immediately on spawn

-- end)
	
-- Callback.add(orb.on_step, function(self)
	
	-- local data = Instance.get_data(self)
	
	-- --surface collision
	-- if ssr_is_colliding_stage(self, self.x, self.y + 5) then
		-- -- self.vspeed = math.min(self.vspeed + 0.09, 4)
		-- if self.vspeed > 0 then
			-- self.vspeed = 0
		-- end
		-- if self.gravity > 0 then
			-- self.gravity = 0
		-- end
	-- end
	
	-- if not data.pickup_timer then 
		-- data.pickup_timer = 15
	-- else
		-- if data.pickup_timer > 0 then
			-- data.pickup_timer = data.pickup_timer - 1
		-- end
	-- end
	
	-- if data.pickup_timer > 0 then return end
	
	-- if not self.target or self.target == -4 then --find the nearest player and set them as the target
		-- self.target = gm.player_util_nearest_player(self.x, self.y, true)
	-- end
	
	-- local actor = self.target
	
	-- --player collision
	-- if self:is_colliding(gm.constants.oP, self.x, self.y) then
		
		-- local val = 5 + (10 * actor:item_count(gauge))
		
		-- if actor.barrier <= 0 then
			-- actor:heal_barrier(val)
		-- else
			-- actor.barrier = actor.barrier + val
		-- end
		
		-- self:destroy()
	-- end

	-- --move to player
	-- local dist = Math.distance(self.x, self.y, actor.x, actor.y)
	
	-- if dist <= 80 or data.foundPlayer then 
		-- -- self.image_blend = Color.LIME

		-- -- self.direction = gm.point_direction(self.x, self.y, self.target.x, self.target.y + (-2 + math.random(0, 4)))
		-- -- self.speed = math.min(self.speed + 0.5, 15) --accelerate up to a max of 15
		
		-- local xdif = math.max(self.x - actor.x, actor.x - self.x)
		-- local ydif = math.max(self.y - actor.y, actor.y - self.y)
		
		-- self.x = gm.approach(self.x, actor.x, xdif * 0.14)
		-- self.y = gm.approach(self.y, actor.y, ydif * 0.14)
		
		-- if not data.foundPlayer then data.foundPlayer = true end
	-- end

-- end)
	
-- Callback.add(orb.on_destroy, function(self)
	-- local data = Instance.get_data(self)
	-- if not data.foundPlayer then return end 

	-- Sound.wrap(gm.constants.wShield):play(self.x, self.y, 0.7, 2.5)
	
	-- local objsparks = Object.find("EfSparks", "ror")
	-- local sparks = objsparks:create(self.x, self.y)
	-- sparks.image_blend = self.image_blend
	-- sparks.image_speed = self.image_speed * 2
	-- sparks.sprite_index = gm.constants.sEfExpDeath
	
-- end)

Callback.add(orb.on_create, function(self)
	self.image_speed = 0.2
	self.image_alpha = 0
	self.volt_val = 1
	self.direction = 135
	self.timer = Math.randomf(30, 40)
	self.speed = 4 + math.random(4)
	self.target = nil
	
	self:instance_sync()
end)

Callback.add(orb.on_draw, function(self)

	local size = (10 * (self.volt_val / 5)) + gm.random_range(-2, 2)
	
	gm.draw_set_color(vColor)
	gm.draw_circle(self.x, self.y, size, 1)
	gm.draw_set_alpha(0.3)
	gm.draw_circle(self.x, self.y, size, 0)
	gm.draw_point_color(self.x, self.y, Color.WHITE)
	gm.draw_set_alpha(1)

end)

--more work tbd for vfx but its more or less meant to parallel infusion rn
local voltPar = Particle.find("JellyBrain")

Callback.add(orb.on_step, function(self)
	if (Global.__pref_graphics_quality >= 3 and math.random(100) < (15 * Global.__vfx_bias)) then
		voltPar:create_color(self.x, self.y, vColor, 1, Particle.System.BELOW)
	end
	
	if self.timer > 0 then
		self.timer = self.timer - 1
	end
	
	if not self.target then
		self.target = Instance.nearest(self.x, self.y, gm.constants.oP) 
	end
	
	local actor = self.target
	
	if GM.actor_is_alive(actor) then
		if self.timer <= 0 then
			self.speed = math.min(self.speed + 0.2, 16)
			local dir = Math.direction(self.x, self.y, actor.x, actor.y)
			
			if Math.distance(self.x, self.y, actor.x, actor.y) < 40 then
				self.direction = dir
			else
				self:turn_towards(self.direction, dir)
			end

		else
			self.speed = math.max(self.speed - 0.2, 0)
		end
		
		if self:is_colliding(actor, self.x, self.y) then
			self:destroy()
		end
		
	else
		self:destroy()
	end
	
end)

Callback.add(orb.on_destroy, function(self)
	
	local actor = self.target
	
	if not actor then return end
	if not GM.actor_is_alive(actor) then return end

	Sound.wrap(gm.constants.wShield):play(self.x, self.y, 0.7, 2.5)
	
	local actorData = Instance.get_data(actor)
	
	if not actorData.volt_val then
		actorData.volt_val = self.volt_val
	else
		actorData.volt_val = actorData.volt_val + self.volt_val
	end
	
	actor.maxshield_base = actor.maxshield_base + self.volt_val

	gm.draw_damage(actor.x, actor.y - 50, self.volt_val, false, vColor, 4, 0)
	
	local flash = GM.instance_create(actor.x, actor.y, gm.constants.oEfFlash)
	flash.parent = actor
	flash.image_blend = vColor
	
	actor:queue_recalculate_stats()
	
	self:instance_destroy_sync()
	
end)

Callback.add(Callback.ON_KILL_PROC, function(target, actor)

	local stack = actor:item_count(gauge)
	if stack <= 0 then return end
	if target.elite_type == -1 then return end
	
	--rework 1
	-- local heal = Object.find("EfHeal2", "ror"):create(target.x, target.y)
	-- local val = 6 * actor:item_count(gauge)
	-- Wrap.unwrap(heal).value = actor.maxhp * (val * 0.01)
	
	--rework 2 (current)
	--Elite kills increase shield by 5 (+3) for the rest of the stage
	local orbb = orb:create(target.x, target.y)
	orbb.target = actor
	orbb.volt_val = 2 + (3 * actor:item_count(gauge))
	
end)

Callback.add(Callback.ON_STAGE_START, function()
	for _, actor in ipairs(Instance.find_all(gm.constants.pActor)) do

		local data = Instance.get_data(actor)

		if not data.volt_val then return end
		
		actor.maxshield_base = math.max(0, actor.maxshield_base - data.volt_val)
		actor:queue_recalculate_stats()
		data.volt_val = nil
	end

end)

--rework 1
-- Hook.add_post("gml_Object_oEfHeal2_Destroy_0", function(self, other, result, args)
	-- local actor = self.target
	-- if actor:item_count(gauge) < 1 then return end
	
	-- local healVal = Wrap.unwrap(self).value
	-- actor:heal_barrier(healVal)

	-- gm.draw_damage(actor.x, actor.bbox_top - 20, healVal, false, 5678579, 4, 0)
	
-- end)

-- Hook.add_pre("gml_Object_oEfHeal2_Draw_0", function(self, other, result, args)
	-- local actor = self.target
	
	-- if actor:item_count(gauge) < 1 then return end

	-- local healVal = Wrap.unwrap(self).value
	
	-- gm.draw_set_color(vColor)
	-- gm.draw_circle(self.x, self.y, 12, 1)
	-- gm.draw_circle(self.x, self.y, 12 * (healVal / 10), 1)
	-- gm.draw_set_alpha(0.1)
	-- gm.draw_circle(self.x, self.y, 12 * (healVal / 10), 0)
	-- gm.draw_point_color(self.x, self.y, Color.WHITE)
	-- gm.draw_set_alpha(1)
	
-- end)