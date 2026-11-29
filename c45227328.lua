--転生炎獣の神剣
local s,id,o=GetID()
-- 初始化卡片效果，注册①发动特召并装备、②堆墓加攻、③墓地回收效果
function s.initial_effect(c)
	-- ①：从自己的手卡·墓地把1只「转生炎兽」怪兽特殊召唤，把这张卡装备。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_EQUIP)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,id)
	e1:SetTarget(s.target)
	e1:SetOperation(s.activate)
	c:RegisterEffect(e1)
	-- ②：从卡组把1只「转生炎兽」怪兽送去墓地才能发动。装备怪兽的攻击力上升送去墓地的怪兽的等级×300。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_ATKCHANGE)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_SZONE)
	e2:SetCountLimit(1,id+o)
	e2:SetCost(s.atkcost)
	e2:SetTarget(s.atktg)
	e2:SetOperation(s.atkop)
	c:RegisterEffect(e2)
	-- ③：从自己墓地把装备卡以外的3张「转生炎兽」卡返回卡组，墓地的这张卡加入手卡。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,2))
	e3:SetCategory(CATEGORY_TODECK+CATEGORY_TOHAND)
	e3:SetType(EFFECT_TYPE_IGNITION)
	e3:SetRange(LOCATION_GRAVE)
	e3:SetCountLimit(1,id+o*2)
	e3:SetTarget(s.thtg)
	e3:SetOperation(s.thop)
	c:RegisterEffect(e3)
end
-- 过滤函数：筛选手卡·墓地中可以特殊召唤的「转生炎兽」怪兽
function s.spfilter(c,e,tp)
	return c:IsSetCard(0x119) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- ①效果发动检查：确认怪兽区有空位且手卡·墓地有可特召的「转生炎兽」怪兽
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己主要怪兽区是否有可用空位
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 检查手卡或墓地中是否存在可特殊召唤的「转生炎兽」怪兽
		and Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_HAND+LOCATION_GRAVE,0,1,nil,e,tp) end
	-- 设置操作信息：从手卡·墓地特殊召唤1只怪兽
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_HAND+LOCATION_GRAVE)
	-- 设置操作信息：将这张卡作为装备卡装备
	Duel.SetOperationInfo(0,CATEGORY_EQUIP,e:GetHandler(),1,0,0)
end
-- 装备限制函数：限定这张卡只能装备给所特召的那只怪兽
function s.eqlimit(e,c)
	return e:GetOwner()==c
end
-- ①效果处理：从手卡·墓地选1只「转生炎兽」怪兽特召，并将这张卡装备给它
function s.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 若自己怪兽区没有空位则中止处理
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	local c=e:GetHandler()
	-- 发送提示信息，让玩家选择要特殊召唤的怪兽
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 经过王家长眠之谷过滤后，从手卡或墓地选择1只符合条件的「转生炎兽」怪兽
	local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.spfilter),tp,LOCATION_HAND+LOCATION_GRAVE,0,1,1,nil,e,tp)
	local tc=g:GetFirst()
	-- 若成功特殊召唤该怪兽且自身仍与连锁相关，则将这张卡装备给该怪兽
	if tc and Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)~=0 and c:IsRelateToChain() and Duel.Equip(tp,c,tc) then
		-- 将这张卡装备给特殊召唤的怪兽，并设置只能装备给该怪兽的装备对象限制。
		local e1=Effect.CreateEffect(tc)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_EQUIP_LIMIT)
		e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD)
		e1:SetValue(s.eqlimit)
		c:RegisterEffect(e1)
	end
end
-- 过滤函数：筛选卡组中具有等级且可作为代价送去墓地的「转生炎兽」怪兽
function s.atkfilter(c)
	return c:IsType(TYPE_MONSTER) and c:IsSetCard(0x119) and c:IsLevelAbove(1) and c:IsAbleToGraveAsCost()
end
-- ②效果代价支付：从卡组选1只持有等级的「转生炎兽」怪兽送去墓地并记录其等级
function s.atkcost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查卡组中是否存在符合条件的「转生炎兽」怪兽
	if chk==0 then return Duel.IsExistingMatchingCard(s.atkfilter,tp,LOCATION_DECK,0,1,nil) end
	-- 发送提示信息，让玩家选择要送去墓地的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)  --"请选择要送去墓地的卡"
	-- 从自己卡组选择1只符合条件的「转生炎兽」怪兽
	local g=Duel.SelectMatchingCard(tp,s.atkfilter,tp,LOCATION_DECK,0,1,1,nil)
	-- 将所选怪兽作为代价送去墓地
	Duel.SendtoGrave(g,REASON_COST)
	e:SetLabel(g:GetFirst():GetLevel())
end
-- ②效果目标检查：确认这张卡当前存在装备对象怪兽
function s.atktg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():GetEquipTarget() end
end
-- ②效果处理：使表侧表示的装备怪兽攻击力上升所送墓怪兽等级×300
function s.atkop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local tc=c:GetEquipTarget()
	if tc and tc:IsFaceup() then
		-- 装备怪兽的攻击力永久上升送去墓地的怪兽的等级×300。
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_UPDATE_ATTACK)
		e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e1:SetValue(e:GetLabel()*300)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD)
		tc:RegisterEffect(e1)
	end
end
-- 过滤函数：筛选墓地中装备卡以外可返回卡组的「转生炎兽」卡
function s.tdfilter(c)
	return not c:IsType(TYPE_EQUIP) and c:IsSetCard(0x119) and c:IsAbleToDeck()
end
-- ③效果目标检查：确认墓地有至少3张可回卡组的非装备「转生炎兽」卡且自身可回手
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查墓地中符合s.tdfilter条件的卡是否达到3张
	if chk==0 then return Duel.IsExistingMatchingCard(s.tdfilter,tp,LOCATION_GRAVE,0,3,nil)
		and e:GetHandler():IsAbleToHand() end
	-- 设置操作信息：将墓地3张卡返回卡组
	Duel.SetOperationInfo(0,CATEGORY_TODECK,nil,3,tp,LOCATION_GRAVE)
	-- 设置操作信息：将这张卡加入手卡
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,e:GetHandler(),1,0,0)
end
-- ③效果处理：从墓地选3张符合条件的卡洗回卡组后，将墓地的这张卡加入手卡
function s.thop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取墓地中不受王家长眠之谷影响的符合s.tdfilter条件的卡片组
	local sg=Duel.GetMatchingGroup(aux.NecroValleyFilter(s.tdfilter),tp,LOCATION_GRAVE,0,nil)
	if sg:GetCount()<3 then return end
	-- 发送提示信息，让玩家选择要返回卡组的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)  --"请选择要返回卡组的卡"
	local g=sg:Select(tp,3,3,nil)
	if g:GetCount()>0 then
		-- 向双方展示被选中的3张卡
		Duel.HintSelection(g)
		-- 将选中的3张卡洗回卡组并确认返回数量是否为3
		if Duel.SendtoDeck(g,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)==3
			and g:IsExists(Card.IsLocation,3,nil,LOCATION_DECK+LOCATION_EXTRA)
			-- 确认这张卡仍与当前连锁相关且不受王家长眠之谷效果限制
			and c:IsRelateToChain() and aux.NecroValleyFilter()(c) then
			-- 将墓地的这张卡加入自己手卡
			Duel.SendtoHand(c,nil,REASON_EFFECT)
			-- 向对方展示加入手卡的这张卡
			Duel.ConfirmCards(1-tp,c)
		end
	end
end
