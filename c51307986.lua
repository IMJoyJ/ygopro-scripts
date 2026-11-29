--Skyborne Blue Cularsaw
local s,id,o=GetID()
-- 初始化卡牌效果：设置苏生限制与融合召唤手续，并注册融合召唤成功时的装备效果(e1)与无效对方魔陷发动的诱发即时效果(e2)
function s.initial_effect(c)
	c:EnableReviveLimit()
	-- 添加融合召唤条件：需要等级8以上的暗属性怪兽与战士族怪兽各1只作为融合素材
	aux.AddFusionProcFun2(c,s.ffilter,aux.FilterBoolFunction(Card.IsRace,RACE_WARRIOR),true)
	-- ①：这张卡融合召唤的场合才能发动。从自己·对方的墓地·除外状态把1只战士族怪兽或表侧表示的对方怪兽当作使攻击力·守备力上升500的装备魔法卡使用给这张卡装备。（这个卡名的①效果1回合只能使用1次）
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetProperty(EFFECT_FLAG_DELAY)
	e1:SetCode(EVENT_SPSUMMON_SUCCESS)
	e1:SetCountLimit(1,id)
	e1:SetCondition(s.eqcon)
	e1:SetTarget(s.eqtg)
	e1:SetOperation(s.eqop)
	c:RegisterEffect(e1)
	-- ②：对方把魔法·陷阱卡的效果发动时，把自己场上1张表侧表示或装备中的装备卡送去墓地才能发动。那个发动无效。（这个卡名的②效果1回合只能使用1次）
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_NEGATE)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetProperty(EFFECT_FLAG_DAMAGE_STEP+EFFECT_FLAG_DAMAGE_CAL)
	e2:SetCode(EVENT_CHAINING)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1,id+o)
	e2:SetCondition(s.negcon)
	e2:SetCost(s.negcost)
	e2:SetTarget(s.negtg)
	e2:SetOperation(s.negop)
	c:RegisterEffect(e2)
end
-- 融合素材1的过滤函数：检查怪兽等级是否在8星以上且融合属性为暗属性
function s.ffilter(c)
	return c:IsLevelAbove(8) and c:IsFusionAttribute(ATTRIBUTE_DARK)
end
-- 效果①的发动条件：检查这张卡是否为融合召唤出场
function s.eqcon(e)
	return e:GetHandler():IsSummonType(SUMMON_TYPE_FUSION)
end
-- 过滤可作为装备卡的怪兽：需为己方或对方的墓地·除外区中表侧表示的战士族怪兽或对方怪兽，且未受限制并满足场上唯一性检查
function s.eqfilter(c,tp)
	return (c:IsRace(RACE_WARRIOR) or c:IsControler(1-tp)) and c:IsType(TYPE_MONSTER) and c:IsFaceup()
		and not c:IsForbidden() and c:CheckUniqueOnField(tp,LOCATION_SZONE)
end
-- 效果①的发动检测：确认己方魔陷区存在空位且双方墓地·除外区存在满足条件的怪兽
function s.eqtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 在发动检查阶段确认己方魔法与陷阱区域仍有可用空位
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_SZONE)>0
		-- 检查双方墓地·除外区是否存在至少1只满足条件的装备候选怪兽
		and Duel.IsExistingMatchingCard(s.eqfilter,tp,LOCATION_GRAVE+LOCATION_REMOVED,LOCATION_GRAVE+LOCATION_REMOVED,1,nil,tp) end
end
-- 效果①的处理函数：选择1只满足条件的怪兽给这张卡装备，并为其赋予装备对象限制与攻守上升500的效果
function s.eqop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 若己方魔陷区已无空位或这张卡已不与当前连锁关联或不再表侧表示则中止处理
	if Duel.GetLocationCount(tp,LOCATION_SZONE)==0 or not c:IsRelateToChain() or not c:IsFaceup() then return end
	-- 发送选择提示，要求玩家选择要当作装备卡装备的怪兽
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)  --"请选择要装备的卡"
	-- 从双方墓地·除外区选择1只不受王家长眠之谷影响且满足条件的怪兽
	local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.eqfilter),tp,LOCATION_GRAVE+LOCATION_REMOVED,LOCATION_GRAVE+LOCATION_REMOVED,1,1,nil,tp)
	local tc=g:GetFirst()
	-- 若未能选出怪兽或装备操作失败则中止后续效果赋予
	if not tc or not Duel.Equip(tp,tc,c) then return end
	-- 限定该装备卡只能装备于将其装备的这张融合怪兽
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetProperty(EFFECT_FLAG_OWNER_RELATE)
	e1:SetCode(EFFECT_EQUIP_LIMIT)
	e1:SetValue(s.eqlimit)
	e1:SetReset(RESET_EVENT+RESETS_STANDARD)
	tc:RegisterEffect(e1)
	-- 装备怪兽的攻击力·守备力上升500
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_EQUIP)
	e2:SetCode(EFFECT_UPDATE_ATTACK)
	e2:SetValue(500)
	e2:SetReset(RESET_EVENT+RESETS_STANDARD)
	tc:RegisterEffect(e2)
	local e3=e2:Clone()
	e3:SetCode(EFFECT_UPDATE_DEFENSE)
	tc:RegisterEffect(e3)
end
-- 装备限制判定函数：仅允许装备在效果持有者（原融合怪兽）身上
function s.eqlimit(e,c)
	return e:GetOwner()==c
end
-- 效果②的发动条件：这张卡未被战斗破坏、对方发动魔法·陷阱卡的效果且该连锁可被无效
function s.negcon(e,tp,eg,ep,ev,re,r,rp)
	return not e:GetHandler():IsStatus(STATUS_BATTLE_DESTROYED)
		-- 检查连锁发动者为对方且发动的是魔法·陷阱卡的效果，并且该连锁能够被无效
		and ep~=tp and re:IsActiveType(TYPE_SPELL+TYPE_TRAP) and Duel.IsChainNegatable(ev)
end
-- 过滤可作为代价送墓的装备卡：需为表侧表示或正在装备中的装备卡且可作为代价送去墓地
function s.cfilter(c)
	return c:IsType(TYPE_EQUIP) and c:IsAbleToGraveAsCost()
		and (c:IsFaceup() or c:GetEquipTarget()~=nil)
end
-- 效果②的代价函数：从己方场上选择1张满足条件的装备卡送去墓地
function s.negcost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 在发动检查阶段确认己方场上是否存在可作为代价送墓的装备卡
	if chk==0 then return Duel.IsExistingMatchingCard(s.cfilter,tp,LOCATION_ONFIELD,0,1,nil) end
	-- 发送选择提示，要求玩家选择要作为代价送去墓地的装备卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)  --"请选择要送去墓地的卡"
	-- 从己方场上选择1张满足条件的装备卡
	local g=Duel.SelectMatchingCard(tp,s.cfilter,tp,LOCATION_ONFIELD,0,1,1,nil)
	-- 将选中的装备卡作为发动代价送去墓地
	Duel.SendtoGrave(g,REASON_COST)
end
-- 效果②的目标设定：在确认发动时向引擎声明将要无效该连锁的操作信息
function s.negtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 向引擎声明当前连锁将执行使对方发动无效(CATEGORY_NEGATE)的操作
	Duel.SetOperationInfo(0,CATEGORY_NEGATE,eg,1,0,0)
end
-- 效果②的处理函数：使触发连锁的对方魔法·陷阱发动无效
function s.negop(e,tp,eg,ep,ev,re,r,rp)
	-- 执行无效指定连锁序号ev的发动操作
	Duel.NegateActivation(ev)
end
