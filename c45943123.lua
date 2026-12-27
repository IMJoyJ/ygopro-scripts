--エアー・トルピード
-- 效果：
-- 这个卡名的①②的效果1回合只能有1次使用其中任意1个。
-- ①：以自己场上1只水属性超量怪兽为对象才能发动。那只怪兽1个超量素材取除，给与对方为自己手卡数量×400伤害。那只怪兽的攻击力直到回合结束时上升这个效果给与的伤害的数值。
-- ②：从自己墓地把这张卡和1只水属性超量怪兽除外才能发动。自己从卡组抽2张。
function c45943123.initial_effect(c)
	-- 这个卡名的①②的效果1回合只能有1次使用其中任意1个。 ①：以自己场上1只水属性超量怪兽为对象才能发动。那只怪兽1个超量素材取除，给与对方为自己手卡数量×400伤害。那只怪兽的攻击力直到回合结束时上升这个效果给与的伤害的数值。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(45943123,0))  --"伤害"
	e1:SetCategory(CATEGORY_DAMAGE+CATEGORY_ATKCHANGE)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetCountLimit(1,45943123)
	e1:SetTarget(c45943123.target)
	e1:SetOperation(c45943123.activate)
	c:RegisterEffect(e1)
	-- 这个卡名的①②的效果1回合只能有1次使用其中任意1个。 ②：从自己墓地把这张卡和1只水属性超量怪兽除外才能发动。自己从卡组抽2张。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(45943123,1))  --"抽卡"
	e2:SetCategory(CATEGORY_DRAW)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetCountLimit(1,45943123)
	e2:SetCost(c45943123.drcost)
	e2:SetTarget(c45943123.drtg)
	e2:SetOperation(c45943123.drop)
	c:RegisterEffect(e2)
end
-- 过滤条件：自己场上表侧表示的水属性超量怪兽，且可以作为效果（REASON_EFFECT）取除至少 1 个超量素材
function c45943123.cfilter(c,tp)
	return c:IsFaceup() and c:IsAttribute(ATTRIBUTE_WATER) and c:IsType(TYPE_XYZ) and c:CheckRemoveOverlayCard(tp,1,REASON_EFFECT)
end
-- 效果①的发动检测与取对象处理：计算不计正在从手卡发动的这张卡本身的当前手卡数量，校验有对象且手卡数大于 0，选择对象并设置伤害操作信息
function c45943123.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	local b=e:IsHasType(EFFECT_TYPE_ACTIVATE) and e:GetHandler():IsLocation(LOCATION_HAND)
	-- 统计自己当前手卡数量（若本卡正在从手卡发动则下一行会减 1）
	local ct=Duel.GetFieldGroupCount(tp,LOCATION_HAND,0)
	if b then ct=ct-1 end
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(tp) and c45943123.cfilter(chkc,tp) end
	if chk==0 then
		-- 发动条件检测：检查自己怪兽区是否存在符合条件的水属性超量怪兽可成为对象，且除去本卡自身后仍有至少 1 张手卡
		return Duel.IsExistingTarget(c45943123.cfilter,tp,LOCATION_MZONE,0,1,nil,tp) and ct>0
	end
	-- 向玩家发出提示信息：请选择效果的对象
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)  --"请选择效果的对象"
	-- 让玩家从自己怪兽区选择 1 只符合条件的水属性超量怪兽作为对象
	local g=Duel.SelectTarget(tp,c45943123.cfilter,tp,LOCATION_MZONE,0,1,1,nil,tp)
	-- 设置操作信息：预计给与对方为自己手卡数量×400 的效果伤害
	Duel.SetOperationInfo(0,CATEGORY_DAMAGE,nil,0,1-tp,ct*400)
end
-- 效果①的处理函数：取除对象的 1 个超量素材，按当前手卡数×400 给与对方伤害，并令仍表侧表示的对象怪兽攻击力直到回合结束时上升实际伤害数值（注：第 46 行存在 LUA108 真实缺陷）
function c45943123.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁指定的第 1 个对象怪兽
	local tc=Duel.GetFirstTarget()
	-- 【真实缺陷 / LUA108】Card.RemoveOverlayCard 在 ocgcore（libcard.cpp:1615-1617）返回整型（实际取除的超量素材数量），而在 Lua 中数字 0 也判定为真（仅 false 和 nil 为假）。若处理时因连锁效果导致对象无法取除素材而返回 0，该 if 分支仍会错误进入，导致未取除素材却照常给与伤害并提升攻击力。正确做法：改为 tc:RemoveOverlayCard(tp,1,1,REASON_EFFECT)>0（或 ~=0）。
	if tc:IsRelateToEffect(e) and tc:RemoveOverlayCard(tp,1,1,REASON_EFFECT) then
		-- 重新统计当前处理时自己的手卡数量
		local ct=Duel.GetFieldGroupCount(tp,LOCATION_HAND,0)
		if ct>0 then
			-- 以效果原因给与对方为自己手卡数量×400 的伤害，并将对方实际受到的伤害值存入 atk
			local atk=Duel.Damage(1-tp,ct*400,REASON_EFFECT)
			if tc:IsFaceup() then
				-- 那只怪兽的攻击力直到回合结束时上升这个效果给与的伤害的数值。
				local e1=Effect.CreateEffect(e:GetHandler())
				e1:SetType(EFFECT_TYPE_SINGLE)
				e1:SetCode(EFFECT_UPDATE_ATTACK)
				e1:SetValue(atk)
				e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
				tc:RegisterEffect(e1)
			end
		end
	end
end
-- 墓地除外代价过滤条件：水属性超量怪兽且可作为代价除外
function c45943123.drfilter(c)
	return c:IsAttribute(ATTRIBUTE_WATER) and c:IsType(TYPE_XYZ) and c:IsAbleToRemoveAsCost()
end
-- 效果②的发动代价预检：检查这张卡自身与墓地中另一只水属性超量怪兽均满足可作为代价除外的条件
function c45943123.drcost(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then return c:IsAbleToRemoveAsCost()
		-- 发动代价预检：检查自己墓地除这张卡自身外是否存在至少 1 只可作为代价除外的水属性超量怪兽
		and Duel.IsExistingMatchingCard(c45943123.drfilter,tp,LOCATION_GRAVE,0,1,c) end
	-- 向玩家发出提示信息：请选择要除外的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)  --"请选择要除外的卡"
	-- 让玩家从自己墓地除这张卡自身外选择 1 只水属性超量怪兽
	local g=Duel.SelectMatchingCard(tp,c45943123.drfilter,tp,LOCATION_GRAVE,0,1,1,c)
	g:AddCard(c)
	-- 以代价原因（REASON_COST）将所选超量怪兽与这张卡自身一并表侧除外
	Duel.Remove(g,POS_FACEUP,REASON_COST)
end
-- 效果②的发动检测：检查自己是否可以抽 2 张卡，并设置对象玩家、参数及抽卡操作信息
function c45943123.drtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动条件检测：检查自己是否可以因效果抽 2 张卡
	if chk==0 then return Duel.IsPlayerCanDraw(tp,2) end
	-- 将当前连锁的对象玩家设置为自己
	Duel.SetTargetPlayer(tp)
	-- 将当前连锁的对象参数（抽卡数）设置为 2
	Duel.SetTargetParam(2)
	-- 设置操作信息：预计自己抽 2 张卡
	Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,2)
end
-- 效果②的处理函数：获取连锁指定的目标玩家与抽卡数量并执行效果抽卡
function c45943123.drop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁的对象玩家与对象参数（抽卡数）
	local p,d=Duel.GetChainInfo(0,CHAININFO_TARGET_PLAYER,CHAININFO_TARGET_PARAM)
	-- 让目标玩家以效果原因抽取指定数量的卡片（2 张）
	Duel.Draw(p,d,REASON_EFFECT)
end
