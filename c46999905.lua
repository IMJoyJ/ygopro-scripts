--絆醒師セームベル
-- 效果：
-- ←7 【灵摆】 7→
-- 这个卡名的灵摆效果1回合只能使用1次。
-- ①：另一边的自己的灵摆区域有和这张卡相同等级的灵摆怪兽卡存在的场合才能发动。另一边的自己的灵摆区域的卡破坏，这张卡特殊召唤。
-- 【怪兽效果】
-- 这个卡名的怪兽效果1回合只能使用1次。
-- ①：这张卡已在怪兽区域存在的状态，自己场上有其他怪兽特殊召唤的场合才能发动。和这张卡相同等级的1只怪兽从手卡特殊召唤。
function c46999905.initial_effect(c)
	-- 注册灵摆怪兽属性（灵摆召唤及作为魔法卡发动至灵摆区）
	aux.EnablePendulumAttribute(c)
	-- ①（灵摆效果）：另一边的自己的灵摆区域有和这张卡相同等级的灵摆怪兽卡存在的场合才能发动。另一边的自己的灵摆区域的卡破坏，这张卡特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(46999905,0))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_DESTROY)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_PZONE)
	e1:SetCountLimit(1,46999905)
	e1:SetCondition(c46999905.spcon)
	e1:SetTarget(c46999905.sptg)
	e1:SetOperation(c46999905.spop)
	c:RegisterEffect(e1)
	-- ①（怪兽效果）：这张卡已在怪兽区域存在的状态，自己场上有其他怪兽特殊召唤的场合才能发动。和这张卡相同等级的1只怪兽从手卡特殊召唤。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(46999905,1))
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e2:SetProperty(EFFECT_FLAG_DELAY)
	e2:SetCode(EVENT_SPSUMMON_SUCCESS)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1,46999906)
	e2:SetCondition(c46999905.spcon2)
	e2:SetTarget(c46999905.sptg2)
	e2:SetOperation(c46999905.spop2)
	c:RegisterEffect(e2)
end
-- 灵摆效果条件过滤函数：判断另一侧灵摆区卡片等级是否与本卡相同
function c46999905.filter(c,mc)
	return c:IsLevel(mc:GetLevel())
end
-- 灵摆效果发动条件函数：检查自己另一边的灵摆区是否存在与本卡等级相同的灵摆怪兽卡
function c46999905.spcon(e,tp,eg,ep,ev,re,r,rp)
	-- 检查自己灵摆区（排除本卡）是否存在至少1张等级与本卡相同的卡
	return Duel.IsExistingMatchingCard(c46999905.filter,tp,LOCATION_PZONE,0,1,e:GetHandler(),e:GetHandler())
end
-- 灵摆效果发动目标检查函数：检查主要怪兽区有空格且本卡可被特召，并设置破坏另一侧灵摆区卡与特召本卡的操作信息
function c46999905.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	-- 发动前检查自己主要怪兽区有空位且本卡可被特殊召唤
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and c:IsCanBeSpecialSummoned(e,0,tp,false,false) end
	-- 获取自己另一边的灵摆区域中的卡tc（排除本卡c）
	local tc=Duel.GetFirstMatchingCard(nil,tp,LOCATION_PZONE,0,c)
	-- 设置破坏操作信息（预计破坏另一侧灵摆区的卡tc，数量1）
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,tc,1,0,0)
	-- 设置特殊召唤操作信息（预计特殊召唤本卡c，数量1）
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,c,1,0,0)
end
-- 灵摆效果处理函数：获取另一侧灵摆区卡并破坏，成功后将本卡特殊召唤；【注意】存在YGO345问题且未检查c:IsRelateToEffect(e)
function c46999905.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 【真缺陷-YGO345】在非发动类连锁效果处理中扫描己方灵摆区时直接传入c作为排除卡且未校验c:IsRelateToEffect(e)；若连锁中本卡曾离场又回到灵摆区，规则上应视为不同卡片，应改用aux.ExceptThisCard(e)并在特召前确认本卡仍与效果关联
	local tc=Duel.GetFirstMatchingCard(nil,tp,LOCATION_PZONE,0,c)
	-- 若找到另一侧灵摆区卡tc且成功破坏tc，则继续执行特殊召唤（未检查c是否仍与效果关联）
	if tc and Duel.Destroy(tc,REASON_EFFECT)~=0 then
		-- 将本卡c以表侧表示特殊召唤到自己场上
		Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)
	end
end
-- 怪兽效果条件辅助函数：检查被特召怪兽的控制者是否为自己tp
function c46999905.cfilter(c,tp)
	return c:IsControler(tp)
end
-- 怪兽效果发动条件函数：事件组eg不包含本卡自身，且存在自己控制被特召的怪兽
function c46999905.spcon2(e,tp,eg,ep,ev,re,r,rp)
	return not eg:IsContains(e:GetHandler()) and eg:IsExists(c46999905.cfilter,1,nil,tp)
end
-- 怪兽效果手卡过滤函数：检查手卡怪兽是否与本卡等级相同且可被特殊召唤
function c46999905.spfilter2(c,e,tp,tc)
	return c:IsLevel(tc:GetLevel()) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- 怪兽效果发动目标检查函数：检查自己主要怪兽区有空位且手卡存在可特召的同等级怪兽
function c46999905.sptg2(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	-- 发动前检查自己主要怪兽区是否有可用空格
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 并检查自己手卡是否存在至少1只与本卡同等级且可特召的怪兽
		and Duel.IsExistingMatchingCard(c46999905.spfilter2,tp,LOCATION_HAND,0,1,nil,e,tp,c) end
	-- 设置特殊召唤操作信息（预计从手卡特召1只怪兽）
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,0,0)
end
-- 怪兽效果处理函数：确认本卡仍表侧且与效果关联、己方有空格后，从手卡选1只同等级怪兽表侧特殊召唤
function c46999905.spop2(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not (c:IsRelateToEffect(e) and c:IsFaceup()) then return end
	-- 处理时再次检查己方主要怪兽区是否仍有空位，没有则中止处理
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	-- 向玩家tp发送选择要特殊召唤的卡的提示信息（"请选择要特殊召唤的卡"）
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让玩家tp从手卡选择1只符合c46999905.spfilter2（同等级可特召）的怪兽
	local sg=Duel.SelectMatchingCard(tp,c46999905.spfilter2,tp,LOCATION_HAND,0,1,1,nil,e,tp,c)
	if sg:GetCount()>0 then
		-- 将选中的手卡怪兽组sg以表侧表示特殊召唤到自己场上
		Duel.SpecialSummon(sg,0,tp,tp,false,false,POS_FACEUP)
	end
end
