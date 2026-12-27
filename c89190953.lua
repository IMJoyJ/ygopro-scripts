--次元融合殺
-- 效果：
-- ①：从自己的手卡·场上·墓地把「幻魔」融合怪兽卡决定的融合素材怪兽除外，把那1只融合怪兽从额外卡组无视召唤条件特殊召唤。这个效果特殊召唤的怪兽的战斗发生的对自己的战斗伤害变成0。自己场上有「神炎皇 乌利亚」「降雷皇 哈蒙」「幻魔皇 拉比艾尔」的其中任意种存在的场合，对方不能对应这张卡的发动把效果发动。
function c89190953.initial_effect(c)
	-- 登记本卡效果中记载的卡名列表：神炎皇 乌利亚、降雷皇 哈蒙、幻魔皇 拉比艾尔
	aux.AddCodeList(c,6007213,32491822,69890967)
	-- ①：从自己的手卡·场上·墓地把「幻魔」融合怪兽决定的融合素材怪兽除外，把那1只融合怪兽从额外卡组无视召唤条件特殊召唤。这个效果特殊召唤的怪兽的战斗发生的对自己的战斗伤害变成0。自己场上有「神炎皇 乌利亚」「降雷皇 哈蒙」「幻魔皇 拉比艾尔」的其中任意种存在的场合，对方不能对应这张卡的发动把效果发动。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_REMOVE+CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetTarget(c89190953.target)
	e1:SetOperation(c89190953.activate)
	c:RegisterEffect(e1)
end
-- 融合素材过滤函数：判定卡片是否可以被除外且不受当前效果影响
function c89190953.filter1(c,e)
	return c:IsAbleToRemove() and not c:IsImmuneToEffect(e)
end
-- 可特殊召唤的「幻魔」融合怪兽过滤函数：检查属于「幻魔」字段、可无视召唤条件特殊召唤，且满足除外素材组合条件（chkf含0x200表示检查自身场上/手卡/墓地合法性）
function c89190953.filter2(c,e,tp,m,chkf)
	return c:IsSetCard(0x144) and c:IsCanBeSpecialSummoned(e,0,tp,true,false) and c:CheckFusionMaterial(m,nil,chkf,true)
end
-- 连锁封锁条件过滤函数：检查场上是否为表侧表示的「神炎皇 乌利亚」「降雷皇 哈蒙」「幻魔皇 拉比艾尔」之一
function c89190953.chfilter(c)
	return c:IsFaceup() and c:IsCode(6007213,32491822,69890967)
end
-- 发动前检查与目标设定：验证是否存在可特召的「幻魔」融合怪兽及足够素材；满足三幻魔条件时设置连锁限制并登记除外与特殊召唤操作信息
function c89190953.target(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		local chkf=tp|0x200
		-- 获取自己手卡、怪兽区及墓地中可作为融合素材除外的卡片组
		local mg=Duel.GetMatchingGroup(c89190953.filter1,tp,LOCATION_HAND+LOCATION_MZONE+LOCATION_GRAVE,0,nil,e)
		-- 检查自己额外卡组是否存在可用当前素材组无视召唤条件特殊召唤的「幻魔」融合怪兽
		return Duel.IsExistingMatchingCard(c89190953.filter2,tp,LOCATION_EXTRA,0,1,nil,e,tp,mg,chkf)
	end
	-- 检查是否为卡片的发动（非复制效果等）且自己场上存在表侧表示的三幻魔之一
	if e:IsHasType(EFFECT_TYPE_ACTIVATE) and Duel.IsExistingMatchingCard(c89190953.chfilter,tp,LOCATION_ONFIELD,0,1,nil) then
		-- 设置连锁限制，使对方不能对应这张卡的发动把效果发动
		Duel.SetChainLimit(c89190953.chainlm)
	end
	-- 登记本次发动将从自己手卡·怪兽区·墓地除外卡片的操作信息
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,nil,0,tp,LOCATION_HAND+LOCATION_MZONE+LOCATION_GRAVE)
	-- 登记本次发动将从自己额外卡组特殊召唤1只怪兽的操作信息
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA)
end
-- 效果结算函数：选择「幻魔」融合怪兽与对应融合素材并除外，再无视召唤条件特殊召唤并赋予战斗伤害归零的持续效果
function c89190953.activate(e,tp,eg,ep,ev,re,r,rp)
	local chkf=tp|0x200
	-- 获取自己手卡·怪兽区·墓地中可除外且不受王家长眠之谷影响的融合素材候选组
	local mg=Duel.GetMatchingGroup(aux.NecroValleyFilter(c89190953.filter1),tp,LOCATION_HAND+LOCATION_MZONE+LOCATION_GRAVE,0,nil,e)
	-- 获取额外卡组中当前素材组可对应无视召唤条件特殊召唤的「幻魔」融合怪兽集合
	local sg=Duel.GetMatchingGroup(c89190953.filter2,tp,LOCATION_EXTRA,0,nil,e,tp,mg,chkf)
	if sg:GetCount()>0 then
		-- 向发动玩家显示选择要特殊召唤的怪兽的操作提示
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
		local tg=sg:Select(tp,1,1,nil)
		local tc=tg:GetFirst()
		-- 让发动玩家从候选素材组中选择所选「幻魔」融合怪兽对应的融合素材
		local mat=Duel.SelectFusionMaterial(tp,tc,mg,nil,chkf,true)
		-- 将选择的融合素材以表侧表示按效果原因除外
		Duel.Remove(mat,POS_FACEUP,REASON_EFFECT)
		-- 插入效果中断，使素材除外与后续的特殊召唤视为不同时处理
		Duel.BreakEffect()
		-- 分步将选择的「幻魔」融合怪兽无视召唤条件表侧表示特殊召唤到自己场上
		if Duel.SpecialSummonStep(tc,0,tp,tp,true,false,POS_FACEUP) then
			-- 这个效果特殊召唤的怪兽的战斗发生的对自己的战斗伤害变成0。
			local e1=Effect.CreateEffect(e:GetHandler())
			e1:SetType(EFFECT_TYPE_SINGLE)
			e1:SetCode(EFFECT_AVOID_BATTLE_DAMAGE)
			e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
			-- 【真实缺陷/YGO302】此处为单卡永续效果 e1（EFFECT_AVOID_BATTLE_DAMAGE）设置了 SetRange(LOCATION_MZONE)，但 SetProperty 只写了 EFFECT_FLAG_CANNOT_DISABLE 而漏写 EFFECT_FLAG_SINGLE_RANGE。按 ocgcore 源码 effect.cpp 逻辑，单卡永续效果未带 EFFECT_FLAG_SINGLE_RANGE 时 SetRange 的范围限制不会生效（虽有 RESETS_STANDARD 离场重置，但范围判定本身失效，如变为里侧等情形不能按单卡范围规则抑制）。正确写法应为 SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_SINGLE_RANGE)。
			e1:SetRange(LOCATION_MZONE)
			e1:SetReset(RESET_EVENT+RESETS_STANDARD)
			e1:SetCondition(c89190953.damcon)
			e1:SetValue(1)
			e1:SetOwnerPlayer(tp)
			tc:RegisterEffect(e1)
			-- 【真实缺陷/YGO332】克隆得到的单卡永续效果 e2（EFFECT_NO_BATTLE_DAMAGE）继承了 e1 的 SetRange(LOCATION_MZONE) 与缺失 EFFECT_FLAG_SINGLE_RANGE 的属性，导致其范围限制同样不会生效。正确写法应在源效果 e1 中补全 EFFECT_FLAG_SINGLE_RANGE（或对 e2 单独补齐）。
			local e2=e1:Clone()
			e2:SetCode(EFFECT_NO_BATTLE_DAMAGE)
			e2:SetCondition(c89190953.damcon2)
			tc:RegisterEffect(e2)
		end
		-- 完成分步特殊召唤流程，使怪兽正式登场并触发相关时点
		Duel.SpecialSummonComplete()
	end
end
-- 伤害归零条件1：当前控制者与原发动玩家相同（怪兽留在自己场上）时，避免自己受到战斗伤害
function c89190953.damcon(e)
	return e:GetHandlerPlayer()==e:GetOwnerPlayer()
end
-- 伤害归零条件2：当前控制者与原发动玩家相反（怪兽控制权移交给对方）时，使其战斗不给原发动玩家造成战斗伤害
function c89190953.damcon2(e)
	return 1-e:GetHandlerPlayer()==e:GetOwnerPlayer()
end
-- 连锁限制判定函数：仅允许原发动玩家本人进行连锁，阻止对方发动效果
function c89190953.chainlm(e,ep,tp)
	return tp==ep
end
