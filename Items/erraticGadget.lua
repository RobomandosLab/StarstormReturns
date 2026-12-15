--wip, needs display and polish
local sprite = Sprite.new("erraticGadget", path.combine(PATH, "Sprites/Items/erraticGadget.png"), 1, 16, 16)

local bal = Item.new("erraticGadget")
bal:set_sprite(sprite)
bal:set_tier(ItemTier.RARE)
bal.loot_tags = Item.LootTag.CATEGORY_DAMAGE

ItemLog.new_from_item(bal)

local balColor = Color.from_rgb(168, 255, 255) --use for lasers later when making the disp

RecalculateStats.add(function(actor, api)
	local stack = actor:item_count(bal)
    if stack <= 0 then return end
    api.critical_chance_add(10)
end)

local zap = Object.find("ChainLightning")

Callback.add(Callback.ON_HIT_PROC, function(actor, victim, hit_info)
	local stacks = actor:item_count(bal)
	if stacks <= 0 then return end

	if hit_info.attack_info.critical and hit_info.attack_info.proc then
		local lightning = zap:create(victim.x, victim.y)
		lightning.parent = actor
		lightning.critical = 0
		lightning.team = actor.team
		lightning.damage = math.ceil(actor.damage * 0.33)
		lightning.blend = balColor
		lightning.bounce = 3
	end

end)

Hook.add_pre("gml_Object_oChainLightning_Step_2", function(self, other)
	if self.image_alpha > 0.1 then return end

	local player = self.parent 
	if (player == nil or player == -4) and self.team == 1 then
		self.parent = gm.player_util_nearest_player(self.x, self.y, true)
		player = self.parent
	end
	if player:item_count(bal) <= 0 then return end
	if self.__ssr_copy_limit then 
		if self.__ssr_copy_limit >= player:item_count(bal) then return end
	end

	--insert cool sound here
	local copy = zap:create(self.x, self.y)
	copy.parent = self.parent
	copy.team = self.team
	copy.range = self.range
	copy.blend = self.blend
	copy.critical = 0
	copy.range = self.range
	copy.damage = self.damage
	
	if not self.__ssr_copy_limit then
		copy.__ssr_copy_limit = 1
	else
		copy.__ssr_copy_limit = self.__ssr_copy_limit + 1
	end

	
end)