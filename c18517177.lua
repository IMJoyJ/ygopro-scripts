--コア・ブラスト
-- 效果：
-- 自己的准备阶段时只有1次，对方场上存在的怪兽数量比自己多的场合，可以直到变成和自己场上存在的怪兽数量相同数量为止把对方场上存在的卡破坏。这个效果在自己场上有名字带有「核成」的怪兽表侧表示存在的场合才能发动。
function c18517177.initial_effect(c)
	-- 永续魔陷/场地卡通用的“允许发动”空效果，无此效果则无法发动
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	c:RegisterEffect(e1)
	-- 自己的准备阶段时只有1次，对方场上存在的怪兽数量比自己多的场合，可以直到变成和自己场上存在的怪兽数量相同数量为止把对方场上存在的卡破坏。这个效果在自己场上有名字带有「核成」的怪兽表侧表示存在的场合才能发动。（真实脚本缺陷 YGO402：e2 未调用 SetCategory(CATEGORY_DESTROY)，与 destg/desop 的破坏操作不符）
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(18517177,0))  --"破坏"
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_PHASE+PHASE_STANDBY)
	e2:SetRange(LOCATION_SZONE)
	e2:SetCountLimit(1)
	e2:SetCondition(c18517177.descon)
	e2:SetTarget(c18517177.destg)
	e2:SetOperation(c18517177.desop)
	c:RegisterEffect(e2)
end
-- 过滤函数：筛选表侧表示且字段为「核成」（0x1d）的卡
function c18517177.cfilter(c)
	return c:IsFaceup() and c:IsSetCard(0x1d)
end
-- e2发动条件：处于自己准备阶段、对方怪兽数量多于自己，且自己怪兽区存在表侧表示的「核成」怪兽
function c18517177.descon(e,tp,eg,ep,ev,re,r,rp)
	-- 检查当前是否为自己的回合
	return Duel.GetTurnPlayer()==tp
		-- 检查自己场上的怪兽数量是否少于对方场上的怪兽数量
		and Duel.GetFieldGroupCount(tp,LOCATION_MZONE,0)<Duel.GetFieldGroupCount(tp,0,LOCATION_MZONE)
		-- 检查自己怪兽区是否至少存在1只表侧表示的「核成」怪兽
		and Duel.IsExistingMatchingCard(c18517177.cfilter,tp,LOCATION_MZONE,0,1,nil)
end
-- e2目标设置：登记破坏对方场上 ct 张卡的操作信息（ct 为双方怪兽数量差）
function c18517177.destg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 获取对方场上所有卡片组成的卡片组 g
	local g=Duel.GetMatchingGroup(aux.TRUE,tp,0,LOCATION_ONFIELD,nil)
	-- 计算对方怪兽数量减去自己怪兽数量的差值 ct
	local ct=Duel.GetFieldGroupCount(tp,0,LOCATION_MZONE)-Duel.GetFieldGroupCount(tp,LOCATION_MZONE,0)
	-- 登记破坏对方场上 ct 张卡的操作信息
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,ct,0,0)
end
-- e2效果处理：计算对方场上总卡数与自己怪兽数量之差 ct，选择对应数量的对方场上卡片并破坏（真实脚本缺陷 YGO402：e2 注册时未设置 e2:SetCategory(CATEGORY_DESTROY)）
function c18517177.desop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取对方场上所有卡片组成的卡片组 g
	local g=Duel.GetMatchingGroup(aux.TRUE,tp,0,LOCATION_ONFIELD,nil)
	-- 计算对方场上卡片总数减去自己怪兽数量的差值 ct
	local ct=g:GetCount()-Duel.GetFieldGroupCount(tp,LOCATION_MZONE,0)
	if ct<=0 then return end
	-- 向自己玩家发送提示：请选择要破坏的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)  --"请选择要破坏的卡"
	local dg=g:Select(tp,ct,ct,nil)
	-- 因效果破坏选中的对方卡片（真实脚本缺陷 YGO402：发动型效果 e2 调用了 Duel.Destroy 且 destg 已登记 CATEGORY_DESTROY，但 e2 未设置 SetCategory(CATEGORY_DESTROY)，影响依赖 Effect.IsHasCategory 的效果判定）
	Duel.Destroy(dg,REASON_EFFECT)
end
