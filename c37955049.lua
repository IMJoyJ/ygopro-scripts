--軍神ガープ
-- 效果：
-- 只要这张卡在场上表侧表示存在，场上存在的怪兽全部变成表侧攻击表示，表示形式不能改变。（这个时候，反转效果怪兽的效果不发动。）此外，1回合只有1次可以把手卡的恶魔族怪兽给对方观看，这张卡的攻击力直到结束阶段时上升观看的卡数量×300的数值。
function c37955049.initial_effect(c)
	-- 只要这张卡在场上表侧表示存在，场上存在的怪兽全部变成表侧攻击表示，表示形式不能改变。（这个时候，反转效果怪兽的效果不发动。）
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_SET_POSITION)
	e1:SetProperty(EFFECT_FLAG_SET_AVAILABLE)
	e1:SetRange(LOCATION_MZONE)
	e1:SetTargetRange(LOCATION_MZONE,LOCATION_MZONE)
	e1:SetValue(POS_FACEUP_ATTACK+NO_FLIP_EFFECT)
	c:RegisterEffect(e1)
	local e2=e1:Clone()
	e2:SetCode(EFFECT_CANNOT_CHANGE_POSITION)
	c:RegisterEffect(e2)
	-- 此外，1回合只有1次可以把手卡的恶魔族怪兽给对方观看，这张卡的攻击力直到结束阶段时上升观看的卡数量×300的数值。（注：atop 中给自身追加的 EFFECT_UPDATE_ATTACK 误设 EFFECT_FLAG_CANNOT_DISABLE 且缺 RESET_DISABLE，不符合官方 FAQ 18191 裁定）
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(37955049,0))  --"攻击上升"
	e3:SetCategory(CATEGORY_ATKCHANGE)
	e3:SetType(EFFECT_TYPE_IGNITION)
	e3:SetCountLimit(1)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCost(c37955049.atcost)
	e3:SetOperation(c37955049.atop)
	c:RegisterEffect(e3)
end
-- 过滤条件：手卡中未处于公开状态的恶魔族怪兽
function c37955049.cfilter(c)
	return c:IsRace(RACE_FIEND) and not c:IsPublic()
end
-- ③效果的代价函数：让 tp 选择至少 1 张（上限 63 张）未公开的恶魔族怪兽给对方确认，洗切手卡并记录数量
function c37955049.atcost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 代价可行性检查：自己手卡是否存在至少 1 张未公开的恶魔族怪兽
	if chk==0 then return Duel.IsExistingMatchingCard(c37955049.cfilter,tp,LOCATION_HAND,0,1,nil) end
	-- 向自己客户端发送选择提示：请选择给对方确认的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_CONFIRM)  --"请选择给对方确认的卡"
	-- 让 tp 从自己手卡选择 1 至 63 张未公开的恶魔族怪兽
	local g=Duel.SelectMatchingCard(tp,c37955049.cfilter,tp,LOCATION_HAND,0,1,63,nil)
	-- 向对方玩家 1-tp 展示所选的恶魔族怪兽
	Duel.ConfirmCards(1-tp,g)
	-- 洗切自己的手卡以重置手卡公开检测状态
	Duel.ShuffleHand(tp)
	e:SetLabel(g:GetCount())
end
-- ③效果的结算函数：若自身表侧且与效果保持联系，赋予自身直到回合结束攻击力上升所展示卡数量×300 的效果（注：第 43/45 行存在 YGO401 裁定缺陷）
function c37955049.atop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsFacedown() or not c:IsRelateToEffect(e) then return end
	-- 这张卡的攻击力直到结束阶段时上升观看的卡数量×300的数值。（注：实际代码误加 EFFECT_FLAG_CANNOT_DISABLE 且缺少 RESET_DISABLE，被无效时攻增不会按 FAQ 18191 失效）
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_UPDATE_ATTACK)
	e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e1:SetValue(e:GetLabel()*300)
	-- [缺陷/YGO401] 仅作用于自身的起动攻守变化效果误设第 43 行 EFFECT_FLAG_CANNOT_DISABLE 且本行未包含 RESET_DISABLE；按官方 OCG FAQ 18191 及 ocgcore field.cpp:2066/effect.cpp:635，自身效果被无效时该攻增应失效且不再恢复，应移除 EFFECT_FLAG_CANNOT_DISABLE 并改为 RESET_EVENT+RESETS_STANDARD+RESET_DISABLE+RESET_PHASE+PHASE_END
	e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
	c:RegisterEffect(e1)
end
