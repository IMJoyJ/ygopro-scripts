--捕食植物トリアンティス
--not fully implemented
-- 效果：
-- （注：暂时无法正常使用）
-- 
-- ←8 【灵摆】 8→
-- ①：只要这张卡在灵摆区域存在，自己把暗属性融合怪兽融合召唤的场合，自己的灵摆区域存在的融合素材怪兽也能作为场上的怪兽来作为融合素材使用。
-- 【怪兽效果】
-- ①：这张卡成为融合召唤的素材，被送去墓地的场合或者表侧加入额外卡组的场合才能发动。选最多有自己场上的怪兽数量的场上的表侧表示怪兽。给那些怪兽各放置1个捕食指示物。有捕食指示物放置的2星以上的怪兽的等级变成1星。
-- 【真实脚本缺陷 - YGO252】卡文灵摆效果①明确限定“把暗属性融合怪兽融合召唤的场合”，且脚本头部已标注 --not fully implemented，但全脚本未出现 ATTRIBUTE_DARK，mtval(e,c) 直接返回 true，未限制融合怪兽属性，导致任何融合召唤都能误将灵摆区怪兽作为融合素材使用。应在 mtval 中加入 c:IsAttribute(ATTRIBUTE_DARK) 等判定。
function c17825378.initial_effect(c)
	-- 为这张灵摆怪兽注册灵摆属性（包括灵摆召唤与作为魔法卡的发动）
	aux.EnablePendulumAttribute(c)
	-- ①：只要这张卡在灵摆区域存在，自己把暗属性融合怪兽融合召唤的场合，自己的灵摆区域存在的融合素材怪兽也能作为场上的怪兽来作为融合素材使用（脚本未实现暗属性限制，见第10行诊断）。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_EXTRA_FUSION_MATERIAL)
	e1:SetRange(LOCATION_PZONE)
	e1:SetTargetRange(LOCATION_PZONE,0)
	e1:SetValue(c17825378.mtval)
	c:RegisterEffect(e1)
	-- ①：这张卡成为融合召唤的素材，被送去墓地的场合或者表侧加入额外卡组的场合才能发动。选最多有自己场上的怪兽数量的场上的表侧表示怪兽。给那些怪兽各放置1个捕食指示物。有捕食指示物放置的2星以上的怪兽的等级变成1星。
	local e2=Effect.CreateEffect(c)
	e2:SetCategory(CATEGORY_COUNTER)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_BE_MATERIAL)
	e2:SetProperty(EFFECT_FLAG_DELAY)
	e2:SetCondition(c17825378.ctcon)
	e2:SetTarget(c17825378.cttg)
	e2:SetOperation(c17825378.ctop)
	c:RegisterEffect(e2)
end
c17825378.mentioned_counter={
	[0x1041]=true,
}
-- 额外融合素材数值回调函数：未校验目标融合怪兽是否为暗属性（直接恒返回 true，属未完整实现缺陷）
function c17825378.mtval(e,c)
	if not c then return true end
	return true
end
-- 检查怪兽效果①发动条件：这张卡作为融合素材被送去墓地或表侧加入额外卡组（且非因回到墓地原因）
function c17825378.ctcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	return c:IsLocation(LOCATION_GRAVE+LOCATION_EXTRA) and r==REASON_FUSION and not c:IsReason(REASON_RETURN)
end
-- 检查怪兽效果①发动目标：自己场上有怪兽且双方场上存在至少1只可放置捕食指示物的表侧怪兽
function c17825378.cttg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 判定自己怪兽区至少有1只怪兽
	if chk==0 then return Duel.GetFieldGroupCount(tp,LOCATION_MZONE,0)>0
		-- 判定双方怪兽区是否存在至少1只可放置1个捕食指示物(0x1041)的怪兽
		and Duel.IsExistingMatchingCard(Card.IsCanAddCounter,tp,LOCATION_MZONE,LOCATION_MZONE,1,nil,0x1041,1) end
end
-- 执行怪兽效果①处理：按自己场上怪兽数量上限选取双方场上的表侧怪兽放置捕食指示物，并将2星以上怪兽等级变为1星
function c17825378.ctop(e,tp,eg,ep,ev,re,r,rp)
	-- 统计自己怪兽区当前的怪兽数量作为最大选择数 ct
	local ct=Duel.GetFieldGroupCount(tp,LOCATION_MZONE,0)
	-- 获取双方怪兽区所有可放置1个捕食指示物的表侧怪兽
	local g=Duel.GetMatchingGroup(Card.IsCanAddCounter,tp,LOCATION_MZONE,LOCATION_MZONE,nil,0x1041,1)
	if ct>0 then
		-- 提示己方玩家选择要放置捕食指示物的怪兽
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_COUNTER)  --"请选择要放置指示物的卡"
		local sg=g:Select(tp,1,ct,nil)
		local sc=sg:GetFirst()
		while sc do
			if sc:AddCounter(0x1041,1) and sc:GetLevel()>1 then
				-- 有捕食指示物放置的2星以上的怪兽的等级变成1星。
				local e1=Effect.CreateEffect(e:GetHandler())
				e1:SetType(EFFECT_TYPE_SINGLE)
				e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
				e1:SetCode(EFFECT_CHANGE_LEVEL)
				e1:SetReset(RESET_EVENT+RESETS_STANDARD)
				e1:SetCondition(c17825378.lvcon)
				e1:SetValue(1)
				sc:RegisterEffect(e1)
			end
			sc=sg:GetNext()
		end
	end
end
-- 等级变更效果的适用条件：只要对象怪兽上仍存在捕食指示物(0x1041)则持续有效
function c17825378.lvcon(e)
	return e:GetHandler():GetCounter(0x1041)>0
end
