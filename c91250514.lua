--タン・ツイスター
-- 效果：
-- 上级召唤的这张卡从场上送去墓地时，从自己卡组抽2张卡。这个效果发动的场合，这张卡从游戏中除外。
function c91250514.initial_effect(c)
	-- 上级召唤的这张卡从场上送去墓地时，从自己卡组抽2张卡。这个效果发动的场合，这张卡从游戏中除外。【真实缺陷/YGO402】效果e1在operation中必然执行Duel.Remove除外自身且target已登记CATEGORY_REMOVE操作信息，但SetCategory仅写了CATEGORY_DRAW而漏写CATEGORY_REMOVE，应修正为e1:SetCategory(CATEGORY_DRAW+CATEGORY_REMOVE)。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(91250514,0))  --"抽卡"
	e1:SetCategory(CATEGORY_DRAW)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_F)
	e1:SetCode(EVENT_TO_GRAVE)
	e1:SetCondition(c91250514.condition)
	e1:SetTarget(c91250514.target)
	e1:SetOperation(c91250514.operation)
	c:RegisterEffect(e1)
end
-- 发动条件c91250514.condition：检查这张卡送去墓地前的位置是否在场上，且是否是通过上级召唤登场的。
function c91250514.condition(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsPreviousLocation(LOCATION_ONFIELD)
		and e:GetHandler():IsSummonType(SUMMON_TYPE_ADVANCE)
end
-- 目标函数c91250514.target：因属于必发诱发效果，chk==0直接返回true；随后分别登记抽2张卡与将自身从墓地除外的操作信息。
function c91250514.target(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 设置操作信息：预计让自己从卡组抽2张卡。
	Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,2)
	-- 设置操作信息：预计将自身（e:GetHandler()）从自己墓地除外。
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,e:GetHandler(),1,tp,LOCATION_GRAVE)
end
-- 效果处理c91250514.operation：先以效果抽2张卡，插入BreakEffect中断后，若本卡仍与本效果关联则将其表侧表示除外。
function c91250514.operation(e,tp,eg,ep,ev,re,r,rp)
	-- 让控制者以效果原因从卡组抽2张卡。
	Duel.Draw(tp,2,REASON_EFFECT)
	-- 插入效果中断（BreakEffect），使后续除外处理与抽卡视为不同时处理。
	Duel.BreakEffect()
	if e:GetHandler():IsRelateToEffect(e) then
		-- 【真实缺陷/YGO402】将自身表侧表示以效果原因除外。静态分析警告属实：e1:SetCategory(CATEGORY_DRAW)遗漏了CATEGORY_REMOVE，而此处实际调用了Duel.Remove且target中已登记SetOperationInfo(0,CATEGORY_REMOVE,...)，会导致依赖GetCategory/IsHasCategory的判定无法识别该效果含有除外处理。正确写法是在e1初始化时改为e1:SetCategory(CATEGORY_DRAW+CATEGORY_REMOVE)。
		Duel.Remove(e:GetHandler(),POS_FACEUP,REASON_EFFECT)
	end
end
