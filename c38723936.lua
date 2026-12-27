--クイズ
-- 效果：
-- 这张卡发动中，对方不能确认墓地里的卡。对方玩家猜发动「谜题」的玩家墓地最下面1张怪兽卡的名字。如果猜中，将被猜的怪兽卡除外。如果猜错，将此怪兽卡在其持有者的场上特殊召唤。
function c38723936.initial_effect(c)
	-- 这张卡发动中，对方不能确认墓地里的卡。对方玩家猜发动「谜题」的玩家墓地最下面1张怪兽卡的名字。如果猜中，将被猜的怪兽卡除外。如果猜错，将此怪兽卡在其持有者的场上特殊召唤。（注：子函数存在 YGO301/YGO384/YGO103/YGO265 等多处缺陷）
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_REMOVE)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCost(c38723936.cost)
	e1:SetTarget(c38723936.target)
	e1:SetOperation(c38723936.activate)
	c:RegisterEffect(e1)
end
-- 发动代价函数：若为卡片发动则注册持续到连锁结束的誓约玩家效果，标记对方在此连锁期间不能确认墓地
function c38723936.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	if e:IsHasType(EFFECT_TYPE_ACTIVATE) then
		-- 这张卡发动中，对方不能确认墓地里的卡。（通过注册带 CARD_QUESTION 描述与 RESET_CHAIN 的玩家提示效果实现；并包含后续过滤、目标检查与猜名结算子函数，注：子函数存在多处缺陷）
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetType(EFFECT_TYPE_FIELD)
		e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET+EFFECT_FLAG_OATH+EFFECT_FLAG_CLIENT_HINT)
		e1:SetDescription(CARD_QUESTION)
		e1:SetTargetRange(0,1)
		e1:SetReset(RESET_CHAIN)
		-- 向自己场上注册该持续至当前连锁结束（RESET_CHAIN）的对方限制提示效果
		Duel.RegisterEffect(e1,tp)
	end
end
-- 过滤条件：属于怪兽卡且可以被除外的卡
function c38723936.filter(c)
	return c:IsType(TYPE_MONSTER) and c:IsAbleToRemove()
end
-- 目标检查函数：校验自己墓地是否有满足条件的怪兽并登记离开墓地的操作信息（注：第 30、31 行存在 YGO301 与 YGO384 缺陷）
function c38723936.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- [缺陷/YGO301] e1 未设置 EFFECT_FLAG_CARD_TARGET（非取对象效果），却调用了 Duel.IsExistingTarget；ocgcore field.cpp:1487 会额外校验 is_capable_be_effect_target，误过滤取对象抗性卡，应改用 Duel.IsExistingMatchingCard
	if chk==0 then return Duel.IsExistingTarget(c38723936.filter,tp,LOCATION_GRAVE,0,1,nil) end
	-- [缺陷/YGO384] 第 6 参数误写为 0 而非 LOCATION_GRAVE（王家长眠之谷类效果严格校验第 6 参数为 LOCATION_GRAVE，此行属无效死代码），且未标注 CATEGORY_SPECIAL_SUMMON/CATEGORY_REMOVE 对应的墓地操作信息
	Duel.SetOperationInfo(0,CATEGORY_LEAVE_GRAVE,nil,1,tp,0)
end
-- 结算函数：找出自己墓地最下方（Sequence 最小）的可除外怪兽，让对方宣言怪兽卡名，猜中则除外、猜错则特殊召唤（注：第 34/44/45 行存在 YGO384/YGO103/YGO265 缺陷）
function c38723936.activate(e,tp,eg,ep,ev,re,r,rp)
	-- [缺陷/YGO384] 纯墓地非取对象结算使卡离开墓地，但 target 缺少有效的 LOCATION_GRAVE SetOperationInfo 且此处漏用 aux.NecroValleyFilter / NecroValleyNegateCheck，导致无法正确受王家长眠之谷效果影响
	local g=Duel.GetMatchingGroup(c38723936.filter,tp,LOCATION_GRAVE,0,nil)
	if g:GetCount()==0 then return end
	local last=g:GetFirst()
	local tc=g:GetNext()
	while tc do
		if tc:GetSequence()<last:GetSequence() then last=tc end
		tc=g:GetNext()
	end
	-- 向对方客户端 1-tp 发送选择提示：请宣言一个卡名
	Duel.Hint(HINT_SELECTMSG,1-tp,HINTMSG_CODE)  --"请宣言一个卡名"
	-- 让对方玩家 1-tp 宣言 1 个怪兽卡卡名并返回卡号 ac
	local ac=Duel.AnnounceCard(1-tp,TYPE_MONSTER,OPCODE_ISTYPE)
	-- [缺陷/YGO103] 不应使用 ac~=last:GetCode() 判定卡名；libcard.cpp:18-29 中 GetCode() 对多卡名/视作其他卡名的卡会返回两个值，此处只取第一个返回值会漏判第二卡名，应改为 not last:IsCode(ac)（libcard.cpp:1007 会同时比对两个卡名）
	if ac~=last:GetCode() then
		-- [缺陷/YGO265] 猜错时从墓地非取对象特殊召唤该怪兽到自己（即持有者）场上；但 e1 未声明 CATEGORY_GRAVE_SPSUMMON 且 target 的 SetOperationInfo 未标注 LOCATION_GRAVE，会导致《屋敷童》《闭锁世界的冥神》等无法连锁（参考官方 FAQ fid=23215）
		Duel.SpecialSummon(last,0,tp,tp,false,false,POS_FACEUP)
	else
		-- 猜中时将该怪兽卡以表侧表示因效果除外
		Duel.Remove(last,POS_FACEUP,REASON_EFFECT)
	end
end
