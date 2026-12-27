--No.95 ギャラクシーアイズ・ダークマター・ドラゴン
-- 效果：
-- 9星怪兽×3
-- 这张卡也能在自己场上的「银河眼」超量怪兽上面重叠来超量召唤。这张卡不能作为超量召唤的素材。
-- ①：这张卡超量召唤成功时，从卡组把3只龙族怪兽送去墓地才能发动（同名卡最多1张）。对方从自身卡组把3只怪兽除外。
-- ②：把这张卡1个超量素材取除才能发动。这个回合，这张卡在同1次的战斗阶段中最多2次可以向怪兽攻击。
function c58820923.initial_effect(c)
	aux.AddXyzProcedure(c,nil,9,3,c58820923.ovfilter,aux.Stringid(58820923,0))  --"是否在「银河眼」超量怪兽上面重叠超量召唤？"
	c:EnableReviveLimit()
	-- 9星怪兽×3；这张卡也能在自己场上的「银河眼」超量怪兽上面重叠来超量召唤。这张卡不能作为超量召唤的素材。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e1:SetCode(EFFECT_CANNOT_BE_XYZ_MATERIAL)
	e1:SetValue(1)
	c:RegisterEffect(e1)
	-- ①：这张卡超量召唤成功时，从卡组把3只龙族怪兽送去墓地才能发动（同名卡最多1张）。对方从自身卡组把3只怪兽除外。【脚本缺陷】e2漏设e2:SetCategory(CATEGORY_REMOVE)
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(58820923,1))
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_SPSUMMON_SUCCESS)
	e2:SetCondition(c58820923.rmcon)
	e2:SetCost(c58820923.rmcost)
	e2:SetTarget(c58820923.rmtg)
	e2:SetOperation(c58820923.rmop)
	c:RegisterEffect(e2)
	-- ②：把这张卡1个超量素材取除才能发动。这个回合，这张卡在同1次的战斗阶段中最多2次可以向怪兽攻击。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(58820923,2))
	e3:SetType(EFFECT_TYPE_IGNITION)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCondition(c58820923.atkcon)
	e3:SetCost(c58820923.atkcost)
	e3:SetTarget(c58820923.atktg)
	e3:SetOperation(c58820923.atkop)
	c:RegisterEffect(e3)
end
-- 记录该卡在No.怪兽系列中的编号为95
aux.xyz_number[58820923]=95
-- 定义重叠超量召唤素材过滤条件：表侧表示的「银河眼」超量怪兽
function c58820923.ovfilter(c)
	return c:IsFaceup() and c:IsSetCard(0x107b) and c:IsType(TYPE_XYZ)
end
-- ①效果的发动条件函数：判断自身是否为超量召唤出场
function c58820923.rmcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsSummonType(SUMMON_TYPE_XYZ)
end
-- 定义①效果的cost过滤条件：龙族怪兽且可以作为代价送去墓地
function c58820923.cfilter(c)
	return c:IsRace(RACE_DRAGON) and c:IsAbleToGraveAsCost()
end
-- ①效果的发动代价函数：检查并从自己卡组选择3只卡名互不相同的龙族怪兽送去墓地
function c58820923.rmcost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 获取自己卡组中所有满足cfilter条件的龙族怪兽
	local g=Duel.GetMatchingGroup(c58820923.cfilter,tp,LOCATION_DECK,0,nil)
	if chk==0 then return g:GetClassCount(Card.GetCode)>2 end
	-- 提示自己选择要送去墓地的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)  --"请选择要送去墓地的卡"
	-- 从满足条件的龙族怪兽中选择3只卡名互不相同的卡
	local tg=g:SelectSubGroup(tp,aux.dncheck,false,3,3)
	-- 将选中的3只龙族怪兽送去墓地作为发动代价
	Duel.SendtoGrave(tg,REASON_COST)
end
-- ①效果的发动前检查函数：确认对方卡组数量大于2且对方玩家可以除外卡片
function c58820923.rmtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查对方卡组是否至少有3张卡
	if chk==0 then return Duel.GetFieldGroupCount(tp,0,LOCATION_DECK)>2
		-- 检查对方玩家是否允许除外卡片
		and Duel.IsPlayerCanRemove(1-tp) end
end
-- 定义①效果的除外过滤条件：怪兽卡且可以被除外
function c58820923.rmfilter(c)
	return c:IsType(TYPE_MONSTER) and c:IsAbleToRemove()
end
-- ①效果的处理函数：对方从自身卡组选择3只怪兽表侧除外
function c58820923.rmop(e,tp,eg,ep,ev,re,r,rp)
	-- 检查对方玩家当前是否仍允许除外卡片，不允许则直接结束处理
	if not Duel.IsPlayerCanRemove(1-tp) then return end
	-- 获取对方卡组中所有可以被除外的怪兽
	local g=Duel.GetMatchingGroup(c58820923.rmfilter,1-tp,LOCATION_DECK,0,nil)
	if g:GetCount()>2 then
		-- 提示对方选择要除外的卡
		Duel.Hint(HINT_SELECTMSG,1-tp,HINTMSG_REMOVE)  --"请选择要除外的卡"
		local sg=g:Select(1-tp,3,3,nil)
		-- 以效果原因将对方选择的3只怪兽表侧除外【脚本缺陷/YGO402】所属效果e2在initial_effect中漏设SetCategory(CATEGORY_REMOVE)，会导致依赖IsHasCategory(CATEGORY_REMOVE)的效果判定或AI识别漏判该除外效果；应在e2定义中补上e2:SetCategory(CATEGORY_REMOVE)
		Duel.Remove(sg,POS_FACEUP,REASON_EFFECT)
	end
end
-- ②效果的发动条件函数：判断是否能进入战斗阶段
function c58820923.atkcon(e,tp,eg,ep,ev,re,r,rp)
	-- 检查当前回合玩家能否进入战斗阶段
	return Duel.IsAbleToEnterBP()
end
-- ②效果的发动代价函数：检查并取除自身1个超量素材
function c58820923.atkcost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():CheckRemoveOverlayCard(tp,1,REASON_COST) end
	e:GetHandler():RemoveOverlayCard(tp,1,1,REASON_COST)
end
-- ②效果的发动前检查函数：确认自身当前没有额外的全目标或怪兽攻击次数增益效果
function c58820923.atktg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():GetEffectCount(EFFECT_EXTRA_ATTACK)==0
		and e:GetHandler():GetEffectCount(EFFECT_EXTRA_ATTACK_MONSTER)==0 end
end
-- ②效果的处理函数：若自身仍与效果有联系则赋予本回合最多2次向怪兽攻击的能力
function c58820923.atkop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsRelateToEffect(e) then
		-- 这个回合，这张卡在同1次的战斗阶段中最多2次可以向怪兽攻击。
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e1:SetCode(EFFECT_EXTRA_ATTACK_MONSTER)
		e1:SetValue(1)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		c:RegisterEffect(e1)
	end
end
