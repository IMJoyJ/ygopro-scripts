--マスク・チェンジ
-- 效果：
-- ①：以自己场上1只「英雄」怪兽为对象才能发动。把那只怪兽的属性确认，送去墓地。这个效果让那只怪兽从场上离开的场合，再把持有相同属性的1只「假面英雄」怪兽从额外卡组特殊召唤。
function c21143940.initial_effect(c)
	-- ①：以自己场上1只「英雄」怪兽为对象才能发动。把那只怪兽的属性确认，送去墓地。这个效果让那只怪兽从场上离开的场合，再把持有相同属性的1只「假面英雄」怪兽从额外卡组特殊召唤。（脚本缺陷[YGO402]：e1的SetCategory仅含CATEGORY_SPECIAL_SUMMON，遗漏了必发的送去墓地分类CATEGORY_TOGRAVE，target中也缺少对应的SetOperationInfo）
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetHintTiming(0,TIMING_END_PHASE)
	e1:SetTarget(c21143940.target)
	e1:SetOperation(c21143940.activate)
	c:RegisterEffect(e1)
end
-- 定义过滤函数tfilter：判断候选怪兽是否为与指定属性att相同的「假面英雄」怪兽，能否被特殊召唤，以及离场后额外卡组特招区域是否有空位
function c21143940.tfilter(c,att,e,tp,tc)
	return c:IsSetCard(0xa008) and c:IsAttribute(att)
		-- 检查该卡能否被己方以当前效果正规特殊召唤（忽略苏生限制参数设为true），且将tc离场后仍有可用的额外怪兽区/连接区位置
		and c:IsCanBeSpecialSummoned(e,0,tp,false,true) and Duel.GetLocationCountFromEx(tp,tp,tc,c)>0
end
-- 定义过滤函数filter：判断己方场上表侧表示的「英雄」怪兽对应的属性在额外卡组是否存在满足tfilter的可特招「假面英雄」
function c21143940.filter(c,e,tp)
	return c:IsFaceup() and c:IsSetCard(0x8)
		-- 检查额外卡组是否存在至少1只满足tfilter、与该怪兽当前属性相同且在tc离场后有位置可特招的「假面英雄」怪兽
		and Duel.IsExistingMatchingCard(c21143940.tfilter,tp,LOCATION_EXTRA,0,1,nil,c:GetAttribute(),e,tp,c)
end
-- 定义过滤函数chkfilter：用于对象复检（chkc），确认目标仍为表侧表示的「英雄」怪兽且包含发动时记录的属性att
function c21143940.chkfilter(c,att)
	return c:IsFaceup() and c:IsSetCard(0x8) and (c:GetAttribute()&att)==att
end
-- 定义发动时的对象选择与信息登记函数target：校验对象合法性、提示选择自己场上的「英雄」怪兽作为对象、登记特殊召唤操作信息并记录其属性到Label
function c21143940.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsControler(tp) and chkc:IsLocation(LOCATION_MZONE) and c21143940.chkfilter(chkc,e:GetLabel()) end
	-- 发动可行性校验：确认自己怪兽区存在至少1只满足filter且可成为效果对象的「英雄」怪兽
	if chk==0 then return Duel.IsExistingTarget(c21143940.filter,tp,LOCATION_MZONE,0,1,nil,e,tp) end
	-- 向己方发送选择提示：“请选择要送去墓地的卡”
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)  --"请选择要送去墓地的卡"
	-- 让己方从自己怪兽区选择1只满足filter的「英雄」怪兽作为效果对象
	local g=Duel.SelectTarget(tp,c21143940.filter,tp,LOCATION_MZONE,0,1,1,nil,e,tp)
	-- 设置本次连锁的操作信息：预计从己方额外卡组特殊召唤1只怪兽（缺陷提示：此处同样缺少CATEGORY_TOGRAVE的SetOperationInfo）
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA)
	e:SetLabel(g:GetFirst():GetAttribute())
end
-- 定义效果处理函数activate：将对象怪兽送去墓地并确认离开后，从额外卡组选择并特殊召唤同属性的「假面英雄」怪兽
function c21143940.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 获取本次连锁的第一个（唯一）对象怪兽tc
	local tc=Duel.GetFirstTarget()
	if not tc:IsRelateToEffect(e) then return end
	local att=tc:GetAttribute()
	-- 将对象怪兽tc以效果原因送去墓地；若实际移动数量为0（未能离场）则中断处理（脚本缺陷[YGO402]：e1处理时必然执行Duel.SendtoGrave，但e1:SetCategory未包含CATEGORY_TOGRAVE，且target缺少CATEGORY_TOGRAVE的SetOperationInfo，会影响依赖效果分类判定的卡片效果与AI，应补齐CATEGORY_TOGRAVE）
	if Duel.SendtoGrave(tc,REASON_EFFECT)==0 then return end
	-- 向己方发送选择提示：“请选择要特殊召唤的卡”
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让己方从额外卡组选择1只属性与记录值att相同且当前有空位可特招的「假面英雄」怪兽
	local sg=Duel.SelectMatchingCard(tp,c21143940.tfilter,tp,LOCATION_EXTRA,0,1,1,nil,att,e,tp,nil)
	if sg:GetCount()>0 then
		-- 中断当前效果（使特招与前面的送去墓地视为不同时处理）
		Duel.BreakEffect()
		-- 将选出的「假面英雄」怪兽以表侧表示特殊召唤到己方场上
		Duel.SpecialSummon(sg,0,tp,tp,false,true,POS_FACEUP)
		sg:GetFirst():CompleteProcedure()
	end
end
