--エレメントセイバー・ウィラード
-- 效果：
-- 这个卡名的①的效果1回合只能使用1次。
-- ①：从手卡把2只其他怪兽送去墓地才能发动。这张卡从手卡特殊召唤。
-- ②：只要这张卡在怪兽区域存在，自己场上的「元素灵剑士」怪兽以及「灵神」怪兽受为这张卡的①的效果发动而送去墓地的「元素灵剑士」怪兽的原本属性对应的以下所适用。
-- ●地或者风：不会被战斗破坏。
-- ●水或者炎：不会被效果破坏。
-- ●光或者暗：不会成为对方的效果的对象。
function c71797713.initial_effect(c)
	-- 「这个卡名的①的效果1回合只能使用1次。①：从手卡把2只其他怪兽送去墓地才能发动。这张卡从手卡特殊召唤。」
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(71797713,0))  --"从手卡特殊召唤"
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_HAND)
	e1:SetCountLimit(1,71797713)
	e1:SetCost(c71797713.spcost)
	e1:SetTarget(c71797713.sptg)
	e1:SetOperation(c71797713.spop)
	c:RegisterEffect(e1)
	-- 「②：只要这张卡在怪兽区域存在，自己场上的「元素灵剑士」怪兽以及「灵神」怪兽受为这张卡的①的效果发动而送去墓地的「元素灵剑士」怪兽的原本属性对应的以下所适用。●地或者风：不会被战斗破坏。●水或者炎：不会被效果破坏。●光或者暗：不会成为对方的效果的对象。」（通过自身特召成功时登记永续效果实现）
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_CONTINUOUS)
	e2:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e2:SetCode(EVENT_SPSUMMON_SUCCESS)
	e2:SetCondition(c71797713.regcon)
	e2:SetOperation(c71797713.regop)
	c:RegisterEffect(e2)
	e2:SetLabelObject(e1)
end
-- 代价过滤函数：筛选可作为代价送墓的怪兽，若为「元素灵剑士」也可来自卡组（配合灵神的圣殿），否则须在手卡
function c71797713.costfilter(c)
	return c:IsType(TYPE_MONSTER) and c:IsAbleToGraveAsCost()
		and (c:IsSetCard(0x400d) or c:IsLocation(LOCATION_HAND))
end
-- 属性记录过滤函数：判断送墓的「元素灵剑士」怪兽原本属性是否与指定属性位重叠
function c71797713.regfilter(c,attr)
	return c:IsSetCard(0x400d) and bit.band(c:GetOriginalAttribute(),attr)~=0
end
-- 特殊召唤代价函数：支持「灵神的圣殿」代偿从卡组送墓，选择2只怪兽送墓并记录其中「元素灵剑士」的原本属性分组标志位
function c71797713.spcost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查玩家是否受到「灵神的圣殿」（61557074）允许卡组代偿的效果影响
	local fe=Duel.IsPlayerAffectedByEffect(tp,61557074)
	local loc=LOCATION_HAND
	if fe then loc=LOCATION_HAND+LOCATION_DECK end
	-- 发动条件检查：确认指定位置（手卡或手卡+卡组）存在至少2只除自身外满足条件的怪兽可作为代价送墓
	if chk==0 then return Duel.IsExistingMatchingCard(c71797713.costfilter,tp,loc,0,2,e:GetHandler()) end
	-- 提示玩家选择要送去墓地的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)  --"请选择要送去墓地的卡"
	-- 让玩家从指定位置选择2只除自身外满足条件的怪兽作为代价
	local g=Duel.SelectMatchingCard(tp,c71797713.costfilter,tp,loc,0,2,2,e:GetHandler())
	if g:IsExists(Card.IsLocation,1,nil,LOCATION_DECK) then
		-- 若选择了卡组中的卡，提示「灵神的圣殿」（61557074）效果适用动画并消耗其次数限制
		Duel.Hint(HINT_CARD,0,61557074)
		fe:UseCountLimit(tp)
	end
	local flag=0
	if g:IsExists(c71797713.regfilter,1,nil,ATTRIBUTE_EARTH+ATTRIBUTE_WIND) then flag=bit.bor(flag,0x1) end
	if g:IsExists(c71797713.regfilter,1,nil,ATTRIBUTE_WATER+ATTRIBUTE_FIRE) then flag=bit.bor(flag,0x2) end
	if g:IsExists(c71797713.regfilter,1,nil,ATTRIBUTE_LIGHT+ATTRIBUTE_DARK) then flag=bit.bor(flag,0x4) end
	-- 将选中的2只怪兽以代价原因（REASON_COST）送去墓地
	Duel.SendtoGrave(g,REASON_COST)
	e:SetLabel(flag)
end
-- 对象/信息检查函数：确认自己怪兽区有空位且自身可被特殊召唤，并登记特殊召唤操作信息
function c71797713.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己怪兽区域是否有至少1个可用格子
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and e:GetHandler():IsCanBeSpecialSummoned(e,0,tp,false,false) end
	-- 设置当前连锁的特殊召唤操作信息（对象为自身，数量1）
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,0,0)
end
-- 特殊召唤处理函数：若自身仍与效果关联则从手卡特殊召唤至自己场上
function c71797713.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsRelateToEffect(e) then
		-- 以自身特殊召唤标识（SUMMON_VALUE_SELF）将本卡表侧表示特殊召唤到自己场上
		Duel.SpecialSummon(c,SUMMON_VALUE_SELF,tp,tp,false,false,POS_FACEUP)
	end
end
-- 登记条件函数：仅在通过自身①效果特殊召唤且代价记录的属性标志位不为0时触发
function c71797713.regcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():GetSummonType()==SUMMON_TYPE_SPECIAL+SUMMON_VALUE_SELF and e:GetLabelObject():GetLabel()~=0
end
-- 登记处理函数：读取①效果代价记录的属性标志位，为自身注册对应的场上永续抗性效果
function c71797713.regop(e,tp,eg,ep,ev,re,r,rp)
	local flag=e:GetLabelObject():GetLabel()
	local c=e:GetHandler()
	-- 「●地或者风：不会被战斗破坏。●水或者炎：不会被效果破坏。●光或者暗：不会成为对方的效果的对象。」（适用对象为自己场上的「元素灵剑士」怪兽以及「灵神」怪兽）
	local e0=Effect.CreateEffect(c)
	e0:SetType(EFFECT_TYPE_FIELD)
	e0:SetProperty(EFFECT_FLAG_CLIENT_HINT)
	e0:SetRange(LOCATION_MZONE)
	e0:SetTargetRange(LOCATION_MZONE,0)
	e0:SetTarget(c71797713.immtg)
	e0:SetReset(RESET_EVENT+RESETS_STANDARD)
	if bit.band(flag,0x1)~=0 then
		local e1=e0:Clone()
		e1:SetDescription(aux.Stringid(71797713,1))  --"使用地·风特殊召唤"
		e1:SetCode(EFFECT_INDESTRUCTABLE_BATTLE)
		e1:SetValue(1)
		c:RegisterEffect(e1)
	end
	if bit.band(flag,0x2)~=0 then
		local e2=e0:Clone()
		e2:SetDescription(aux.Stringid(71797713,2))  --"使用水·炎特殊召唤"
		e2:SetCode(EFFECT_INDESTRUCTABLE_EFFECT)
		e2:SetValue(1)
		c:RegisterEffect(e2)
	end
	if bit.band(flag,0x4)~=0 then
		local e3=e0:Clone()
		e3:SetDescription(aux.Stringid(71797713,3))  --"使用光·暗特殊召唤"
		-- 【静态诊断 YGO317 / 真实脚本缺陷】e3 克隆自 e0，仅包含 EFFECT_FLAG_CLIENT_HINT 而缺少 EFFECT_FLAG_IGNORE_IMMUNE。ocgcore 的 card::is_capable_be_effect_target 通过 filter_effect 收集 EFFECT_CANNOT_BE_EFFECT_TARGET，会对免疫怪兽效果的对象过滤掉该抗性，导致己方全抗/不受怪兽效果影响的「元素灵剑士」或「灵神」怪兽无法正常适用「不会成为对方的效果的对象」的抗性。正确思路：在 e3 上单独设置 e3:SetProperty(EFFECT_FLAG_CLIENT_HINT+EFFECT_FLAG_IGNORE_IMMUNE)（不影响 e1/e2）
		e3:SetCode(EFFECT_CANNOT_BE_EFFECT_TARGET)
		-- 设置取对象抗性的过滤值 aux.tgoval，仅阻止成为对方效果的对象
		e3:SetValue(aux.tgoval)
		c:RegisterEffect(e3)
	end
end
-- 抗性适用范围过滤函数：返回该卡是否属于「元素灵剑士」（0x400d）或「灵神」（0x113）字段
function c71797713.immtg(e,c)
	return c:IsSetCard(0x400d,0x113)
end
