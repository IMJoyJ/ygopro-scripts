--見世物ゴブリン
-- 效果：
-- 每次自己的结束阶段，自己卡组最下面的卡给双方确认，那张卡在自己卡组最上面放置或里侧表示从游戏中除外。
function c18658572.initial_effect(c)
	-- 永续魔陷/场地卡通用的“允许发动”空效果，无此效果则无法发动
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	c:RegisterEffect(e1)
	-- 每次自己的结束阶段，自己卡组最下面的卡给双方确认，那张卡在自己卡组最上面放置或里侧表示从游戏中除外。（真实缺陷 YGO402：本效果 e2 的 Operation 调用了 Duel.Remove，但未设置 SetCategory(CATEGORY_REMOVE)）
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(18658572,0))  --"确认卡组"
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_F)
	e2:SetCode(EVENT_PHASE+PHASE_END)
	e2:SetRange(LOCATION_SZONE)
	e2:SetCountLimit(1)
	e2:SetCondition(c18658572.cfcon)
	e2:SetOperation(c18658572.cfop)
	c:RegisterEffect(e2)
end
-- 检查是否为自己的结束阶段且自己卡组至少有1张卡。
function c18658572.cfcon(e,tp,eg,ep,ev,re,r,rp)
	-- 返回当前回合玩家是否为效果控制者且自己卡组数量不为0。
	return Duel.GetTurnPlayer()==tp and Duel.GetFieldGroupCount(tp,LOCATION_DECK,0)~=0
end
-- 获取自己卡组并找到最底部的卡，将其移至卡组顶端给双方确认，再询问控制者是否将其里侧表示除外。（注：本函数调用了 Duel.Remove，但 e2 缺少 SetCategory(CATEGORY_REMOVE)）
function c18658572.cfop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取自己卡组中的所有卡片组。
	local g=Duel.GetFieldGroup(tp,LOCATION_DECK,0)
	if g:GetCount()==0 then return end
	local tc=g:GetMinGroup(Card.GetSequence):GetFirst()
	-- 将原本位于卡组最底部的卡移动到卡组最上方。
	Duel.MoveSequence(tc,SEQ_DECKTOP)
	-- 向双方玩家展示（确认）自己卡组最上方1张卡。
	Duel.ConfirmDecktop(tp,1)
	-- 检查该卡能否被tp里侧表示除外，并弹出提示询问tp是否将其里侧表示除外。
	if tc:IsAbleToRemove(tp,POS_FACEDOWN) and Duel.SelectYesNo(tp,aux.Stringid(18658572,1)) then  --"是否要里侧表示从游戏中除外？"
		-- 禁用紧随其后操作的自动洗切卡组检查，以免除外卡组顶端的卡时触发洗卡。
		Duel.DisableShuffleCheck()
		-- 将确认的那张卡以里侧表示因为效果从游戏中除外。（真实缺陷 YGO402：本发动型效果 e2 的 Operation 调用了 Duel.Remove，但注册 e2 时漏写了 e2:SetCategory(CATEGORY_REMOVE)，会导致依赖 CATEGORY_REMOVE 识别效果分类的卡片交互或判定无法正确识别此效果包含除外操作，应补充 SetCategory(CATEGORY_REMOVE)）
		Duel.Remove(tc,POS_FACEDOWN,REASON_EFFECT)
	end
end
