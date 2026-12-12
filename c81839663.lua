--太陽神の拷問具－バイサー・デス・ショック
-- 效果：
-- 这个卡名的①③的效果1回合各能使用1次。
-- ①：怪兽被送去对方墓地的场合，若自己场上有「太阳神」卡存在则能发动（伤害步骤也能发动）。这张卡从手卡特殊召唤，场上1张其他卡回到手卡·额外卡组，给与对方800伤害。
-- ②：这张卡不会被战斗破坏。
-- ③：这个回合有「不死的太阳神」被送去自己墓地的场合，结束阶段才能发动。墓地的这张卡加入手卡。
local s,id,o=GetID()
-- 初始化卡片效果：登记关联卡「不死的太阳神」，注册①的手卡特殊召唤并弹卡烧血效果、②的不会被战斗破坏永续效果、③的结束阶段墓地回收效果，以及记录「不死的太阳神」送去墓地的全局监听效果。
function s.initial_effect(c)
	-- 为这张卡登记关联卡片密码，标明效果文本中记述了「不死的太阳神」。
	aux.AddCodeList(c,58406693)
	-- 这个卡名的①③的效果1回合各能使用1次。①：怪兽被送去对方墓地的场合，若自己场上有「太阳神」卡存在则能发动（伤害步骤也能发动）。这张卡从手卡特殊召唤，场上1张其他卡回到手卡·额外卡组，给与对方800伤害。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))  --"特殊召唤"
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_TOHAND+CATEGORY_TOEXTRA+CATEGORY_DAMAGE)
	e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e1:SetCode(EVENT_TO_GRAVE)
	e1:SetRange(LOCATION_HAND)
	e1:SetProperty(EFFECT_FLAG_DELAY+EFFECT_FLAG_DAMAGE_STEP+EFFECT_FLAG_DAMAGE_CAL)
	e1:SetCountLimit(1,id)
	e1:SetCondition(s.spcon)
	e1:SetTarget(s.sptg)
	e1:SetOperation(s.spop)
	c:RegisterEffect(e1)
	-- ②：这张卡不会被战斗破坏。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_SINGLE)
	e2:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCode(EFFECT_INDESTRUCTABLE_BATTLE)
	e2:SetValue(1)
	c:RegisterEffect(e2)
	-- 这个卡名的①③的效果1回合各能使用1次。③：这个回合有「不死的太阳神」被送去自己墓地的场合，结束阶段才能发动。墓地的这张卡加入手卡。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,2))  --"回到手卡"
	e3:SetCategory(CATEGORY_TOHAND)
	e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e3:SetCode(EVENT_PHASE+PHASE_END)
	e3:SetRange(LOCATION_GRAVE)
	e3:SetCountLimit(1,id+o)
	e3:SetCondition(s.thcon)
	e3:SetTarget(s.thtg)
	e3:SetOperation(s.thop)
	c:RegisterEffect(e3)
	if not s.global_check then
		s.global_check=true
		-- ③：这个回合有「不死的太阳神」被送去自己墓地的场合
		local ge1=Effect.CreateEffect(c)
		ge1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
		ge1:SetCode(EVENT_TO_GRAVE)
		ge1:SetOperation(s.checkop)
		-- 将全局监听效果注册到决斗中，全程监测双方卡片送去墓地的事件。
		Duel.RegisterEffect(ge1,0)
	end
end
-- 过滤条件函数：判断被送去墓地的卡片c是否为玩家tp控制的「不死的太阳神」。
function s.checkfilter(c,tp)
	return c:IsCode(58406693) and c:IsControler(tp)
end
-- 全局监听处理函数：检查送去墓地的卡片组，若某位玩家的「不死的太阳神」被送去其墓地，则为该玩家记录本回合有效标识。
function s.checkop(e,tp,eg,ep,ev,re,r,rp)
	for p=0,1 do
		-- 检查送去墓地的卡片组中是否存在玩家p的「不死的太阳神」，若有则为其注册持续至本回合结束阶段的标识效果。
		if eg:IsExists(s.checkfilter,1,nil,p) then Duel.RegisterFlagEffect(p,id,RESET_PHASE+PHASE_END,0,1) end
	end
end
-- 过滤条件函数：判断事件中的卡片c是否为被送去对方墓地的怪兽。
function s.cfilter(c,tp)
	return c:IsType(TYPE_MONSTER) and c:IsControler(1-tp)
end
-- ①效果的发动条件函数：判断刚被送去墓地的卡片组中是否存在送去对方墓地的怪兽。
function s.spcon(e,tp,eg,ep,ev,re,r,rp)
	return eg:IsExists(s.cfilter,1,nil,tp)
end
-- 过滤条件函数：判断场上的卡片c是否为表侧表示的「太阳神」卡。
function s.trfilter(c)
	return c:IsSetCard(0x1ef) and c:IsFaceup()
end
-- 过滤条件函数：判断场上的卡片c是否可以返回手卡或额外卡组。
function s.thfiltr(c)
	return c:IsAbleToHand() or c:IsAbleToExtra()
end
-- ①效果的目标检查前半部分：验证己方怪兽区有空位、场上有表侧「太阳神」卡、自身可从手卡特殊召唤，且场上存在可返回手卡·额外卡组的卡。
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动检查：确认己方主要怪兽区域至少有1个可用空位。
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 检查己方场上是否存在至少1张表侧表示的「太阳神」卡。
		and Duel.IsExistingMatchingCard(s.trfilter,tp,LOCATION_ONFIELD,0,1,nil)
		and e:GetHandler():IsCanBeSpecialSummoned(e,0,tp,false,false)
		-- 检查双方场上是否存在至少1张可以返回手卡或额外卡组的卡。
		and Duel.IsExistingMatchingCard(s.thfiltr,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,nil) end
	-- 设置连锁操作信息：预计将手卡中的自身特殊召唤。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,0,0)
	-- 设置连锁操作信息：预计使双方场上1张卡返回手卡（或额外卡组）。
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,PLAYER_ALL,LOCATION_ONFIELD)
	-- 设置连锁操作信息：预计给与对方玩家800点伤害。
	Duel.SetOperationInfo(0,CATEGORY_DAMAGE,nil,0,1-tp,800)
end
-- ①效果的处理函数：将手卡中的自身特殊召唤后，选择场上1张其他卡回到手卡或额外卡组，若成功返回则给与对方800点伤害。
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 确认自身仍与当前连锁相关联，并将其从手卡表侧表示特殊召唤到己方场上且确认特召成功。
	if c:IsRelateToChain() and Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)~=0 then
		-- 向己方玩家发送选择提示信息，提示选择要返回手卡或额外卡组的场上卡片。
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RTOHAND)  --"请选择要返回手牌的卡"
		-- 让己方玩家从双方场上选择自身以外的1张可返回手卡或额外卡组的卡。
		local g=Duel.SelectMatchingCard(tp,s.thfiltr,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,1,c)
		if g:GetCount()>0 then
			-- 为选中的场上卡片显示被选中的动画提示（不取对象选卡提示）。
			Duel.HintSelection(g)
			-- 以效果将选中的卡片返回原本持有者的手卡或额外卡组，并确认其确实已回到手卡或额外卡组。
			if Duel.SendtoHand(g,nil,REASON_EFFECT)~=0 and g:IsExists(Card.IsLocation,1,nil,LOCATION_HAND+LOCATION_EXTRA) then
				-- 给与对方玩家800点效果伤害。
				Duel.Damage(1-tp,800,REASON_EFFECT)
			end
		end
	end
end
-- ③效果的发动条件函数：检查己方本回合是否存在「不死的太阳神」被送去自己墓地的标识。
function s.thcon(e,tp,eg,ep,ev,re,r,rp)
	-- 检查己方是否拥有本卡的回合标识效果，以确认本回合曾有「不死的太阳神」送去己方墓地。
	return Duel.GetFlagEffect(tp,id)~=0
end
-- ③效果的目标函数：检查墓地的自身能否加入手卡，并设置返回手卡的操作信息。
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsAbleToHand() end
	-- 设置连锁操作信息：预计将墓地中的自身加入手卡。
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,e:GetHandler(),1,0,0)
end
-- ③效果的处理函数：确认墓地的自身仍与连锁相关联且不受「王家长眠之谷」无效影响后，将其加入手卡。
function s.thop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 检查自身是否仍与当前连锁相关联，且通过了墓地防「王家长眠之谷」影响的校验。
	if c:IsRelateToChain() and aux.NecroValleyFilter()(c) then
		-- 将墓地中的自身以效果加入原本持有者的手卡。
		Duel.SendtoHand(c,nil,REASON_EFFECT)
	end
end
