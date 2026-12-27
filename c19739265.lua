--サン・アンド・ムーン
-- 效果：
-- 这个卡名的卡在1回合只能发动1张。
-- ①：以自己以及对方场上的怪兽各1只为对象才能发动。那些怪兽各受那表示形式的以下效果适用。
-- ●表侧表示：变成里侧守备表示。
-- ●里侧表示：变成表侧守备表示。
local s,id,o=GetID()
-- 注册卡片的发动效果（速攻魔法，这个卡名的卡在1回合只能发动1张，自由时点取对象）。
function s.initial_effect(c)
	-- ①：以自己以及对方场上的怪兽各1只为对象才能发动。那些怪兽各受那表示形式的以下效果适用。●表侧表示：变成里侧守备表示。●里侧表示：变成表侧守备表示。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_POSITION+CATEGORY_MSET)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,id+EFFECT_COUNT_CODE_OATH)
	e1:SetHintTiming(TIMING_BATTLE_PHASE,TIMINGS_CHECK_MONSTER+TIMING_BATTLE_PHASE)
	e1:SetTarget(s.target)
	e1:SetOperation(s.activate)
	c:RegisterEffect(e1)
end
-- 过滤函数：筛选可以变成里侧守备表示的表侧表示怪兽，或当前为里侧表示的怪兽。
function s.filter(c)
	return (c:IsFaceup() and c:IsCanTurnSet()) or c:IsFacedown()
end
-- [真实脚本缺陷/YGO304] 取对象效果 e1 的目标函数 s.target 声明了 chkc 参数但缺少对象转移校验（如 `if chkc then return false end`）；当其他效果尝试单对象转移时不会拦截，而是落入后续 SelectTarget 流程导致校验异常。
function s.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- 发动条件检查：确认自己场上和对方场上各自存在至少1只符合条件的怪兽。
	if chk==0 then return Duel.IsExistingTarget(s.filter,tp,LOCATION_MZONE,0,1,nil) and Duel.IsExistingTarget(s.filter,tp,0,LOCATION_MZONE,1,nil) end
	-- 向自己玩家发送选择提示：“请选择要改变表示形式的怪兽”（自己场上）。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_POSCHANGE)  --"请选择要改变表示形式的怪兽"
	-- 让自己在自己怪兽区域选择1只符合条件的怪兽并设为连锁对象。
	local g1=Duel.SelectTarget(tp,s.filter,tp,LOCATION_MZONE,0,1,1,nil)
	-- 向自己玩家发送选择提示：“请选择要改变表示形式的怪兽”（对方场上）。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_POSCHANGE)  --"请选择要改变表示形式的怪兽"
	-- 让自己在对方怪兽区域选择1只符合条件的怪兽并设为连锁对象。
	local g2=Duel.SelectTarget(tp,s.filter,tp,0,LOCATION_MZONE,1,1,nil)
	-- 登记对所选的2只怪兽改变表示形式的操作信息。
	Duel.SetOperationInfo(0,CATEGORY_POSITION,g1+g2,2,0,0)
end
-- 效果处理函数：筛选仍与本效果保持联系的对象怪兽，根据各自处理时的表示形式分别变为里侧守备或表侧守备表示。
function s.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁的全部对象卡片组，并过滤掉已失去联系的卡片。
	local gs=Duel.GetChainInfo(0,CHAININFO_TARGET_CARDS):Filter(Card.IsRelateToEffect,nil,e)
	-- 遍历所有仍保持联系的对象怪兽。
	for c in aux.Next(gs) do
		-- 若对象当前为表侧表示则变为里侧守备表示，若为里侧表示则变为表侧守备表示。
		Duel.ChangePosition(c,c:IsFaceup() and POS_FACEDOWN_DEFENSE or POS_FACEUP_DEFENSE)
	end
end
