--7
-- 效果：
-- 当自己场上凑齐3张以表侧表示存在的「7」时，自己抽3张卡。之后，所有的「7」被破坏。当这张卡从场上被送去墓地时，自己回复700基本分。
function c67048711.initial_effect(c)
	-- 当自己场上凑齐3张以表侧表示存在的「7」时，自己抽3张卡。之后，所有的「7」被破坏。（脚本缺陷：e1未调用SetCategory包含CATEGORY_DRAW与CATEGORY_DESTROY，见第36行说明）
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetTarget(c67048711.target)
	e1:SetOperation(c67048711.operation)
	c:RegisterEffect(e1)
	-- 当这张卡从场上被送去墓地时，自己回复700基本分。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(67048711,1))  --"回复"
	e3:SetCategory(CATEGORY_RECOVER)
	e3:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e3:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_F)
	e3:SetCode(EVENT_TO_GRAVE)
	e3:SetCondition(c67048711.reccon)
	e3:SetTarget(c67048711.rectg)
	e3:SetOperation(c67048711.recop)
	c:RegisterEffect(e3)
end
-- 过滤函数：筛选表侧表示且卡号为67048711（「7」）的卡
function c67048711.filter(c)
	return c:IsFaceup() and c:IsCode(67048711)
end
-- 发动时Target函数：chk==0恒为true；若发动时自己魔陷区凑齐3张表侧表示的「7」，则设置抽3张卡与破坏全部表侧「7」的操作信息
function c67048711.target(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 检查自己魔法与陷阱区域表侧表示的「7」数量是否恰好为3张
	if Duel.GetMatchingGroupCount(c67048711.filter,tp,LOCATION_SZONE,0,nil)==3 then
		-- 获取自己场上所有表侧表示的「7」
		local g=Duel.GetMatchingGroup(c67048711.filter,tp,LOCATION_ONFIELD,0,nil)
		-- 设置操作信息：操作者tp抽3张卡（CATEGORY_DRAW）
		Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,3)
		-- 设置操作信息：破坏自己场上所有表侧表示的「7」（CATEGORY_DESTROY）
		Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,g:GetCount(),0,0)
	end
end
-- 发动时Operation函数：根据OperationInfo判断是否标记了抽卡，若是则抽3张卡并在成功后破坏自己场上所有表侧「7」
function c67048711.operation(e,tp,eg,ep,ev,re,r,rp)
	-- 从当前连锁的OperationInfo中读取是否存在CATEGORY_DRAW标记（借此判断发动时是否凑齐了3张「7」）
	local ex=Duel.GetOperationInfo(0,CATEGORY_DRAW)
	if ex then
		-- 【真实脚本缺陷 / YGO316】此处调用了Duel.Draw(tp,3,REASON_EFFECT)（且后续还调用了Duel.Destroy），虽然target函数中在凑齐3张时设置了SetOperationInfo，但效果e1注册时未调用e1:SetCategory(CATEGORY_DRAW+CATEGORY_DESTROY)。因此依赖e:IsHasCategory(CATEGORY_DRAW/CATEGORY_DESTROY)的逻辑无法识别e1包含抽卡（及破坏）效果分类。
		if Duel.Draw(tp,3,REASON_EFFECT)~=0 then
			-- 中断效果处理，使抽卡与破坏「7」视为不同时处理（对应原文「之后」）
			Duel.BreakEffect()
			-- 重新获取自己场上所有表侧表示的「7」
			local g=Duel.GetMatchingGroup(c67048711.filter,tp,LOCATION_ONFIELD,0,nil)
			-- 将自己场上所有表侧表示的「7」以REASON_RULE方式破坏（注意：REASON_RULE会无视破坏抗性与代破效果，系旧脚本常见写法）
			Duel.Destroy(g,REASON_RULE)
		end
	end
end
-- 回复效果的发动条件：检查这张卡送去墓地前的位置是否为场上（LOCATION_ONFIELD）
function c67048711.reccon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsPreviousLocation(LOCATION_ONFIELD)
end
-- 回复效果的目标函数：必发效果chk==0恒为true，设定对象玩家为tp、参数为700并设置CATEGORY_RECOVER操作信息
function c67048711.rectg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 将当前连锁的对象玩家设置为操作者tp
	Duel.SetTargetPlayer(tp)
	-- 将当前连锁的对象参数设置为700
	Duel.SetTargetParam(700)
	-- 设置操作信息：使操作者tp回复700基本分（CATEGORY_RECOVER）
	Duel.SetOperationInfo(0,CATEGORY_RECOVER,nil,0,tp,700)
end
-- 回复效果的处理函数：读取连锁记录的对象玩家与回复数值并执行基本分回复
function c67048711.recop(e,tp,eg,ep,ev,re,r,rp)
	-- 从当前连锁信息中获取对象玩家p与对象参数d（700）
	local p,d=Duel.GetChainInfo(0,CHAININFO_TARGET_PLAYER,CHAININFO_TARGET_PARAM)
	-- 让玩家p用效果回复d点基本分
	Duel.Recover(p,d,REASON_EFFECT)
end
