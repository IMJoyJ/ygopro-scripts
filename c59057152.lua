--聖騎士モルドレッド
-- 效果：
-- ①：这张卡只要在怪兽区域存在，当作通常怪兽使用。
-- ②：只要这张卡有「圣剑」装备魔法卡装备，这张卡变成当作效果怪兽使用并得到以下效果。
-- ●这张卡等级上升1星并变成暗属性。
-- ●1回合1次，自己场上没有这张卡以外的怪兽存在的场合才能发动。从卡组把「圣骑士 莫德雷德」以外的1只「圣骑士」怪兽守备表示特殊召唤，选自己场上1张装备魔法卡破坏。
function c59057152.initial_effect(c)
	-- ①：这张卡只要在怪兽区域存在，当作通常怪兽使用。（未装备「圣剑」装备魔法时增加通常怪兽类型，并由克隆出的e2移除效果怪兽类型）
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e1:SetCode(EFFECT_ADD_TYPE)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCondition(c59057152.eqcon1)
	e1:SetValue(TYPE_NORMAL)
	c:RegisterEffect(e1)
	local e2=e1:Clone()
	e2:SetCode(EFFECT_REMOVE_TYPE)
	e2:SetValue(TYPE_EFFECT)
	c:RegisterEffect(e2)
	-- ②：只要这张卡有「圣剑」装备魔法卡装备，这张卡变成当作效果怪兽使用并得到以下效果。●这张卡等级上升1星并变成暗属性。（e3变为暗属性，克隆出的e4使等级上升1星）
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_SINGLE)
	e3:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e3:SetCode(EFFECT_CHANGE_ATTRIBUTE)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCondition(c59057152.eqcon2)
	e3:SetValue(ATTRIBUTE_DARK)
	c:RegisterEffect(e3)
	local e4=e3:Clone()
	e4:SetCode(EFFECT_UPDATE_LEVEL)
	e4:SetValue(1)
	c:RegisterEffect(e4)
	-- ●1回合1次，自己场上没有这张卡以外的怪兽存在的场合才能发动。从卡组把「圣骑士 莫德雷德」以外的1只「圣骑士」怪兽守备表示特殊召唤，选自己场上1张装备魔法卡破坏。（缺陷：e5的SetCategory漏了CATEGORY_DESTROY，sptg也未设置破坏的OperationInfo）
	local e5=Effect.CreateEffect(c)
	e5:SetDescription(aux.Stringid(59057152,0))  --"特殊召唤"
	e5:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e5:SetType(EFFECT_TYPE_IGNITION)
	e5:SetRange(LOCATION_MZONE)
	e5:SetCountLimit(1)
	e5:SetCondition(c59057152.spcon)
	e5:SetTarget(c59057152.sptg)
	e5:SetOperation(c59057152.spop)
	c:RegisterEffect(e5)
end
-- ①效果的条件函数：检查这张卡当前未装备「圣剑」装备魔法卡
function c59057152.eqcon1(e)
	local eg=e:GetHandler():GetEquipGroup()
	return not eg or not eg:IsExists(Card.IsSetCard,1,nil,0x207a)
end
-- ②效果的条件函数：检查这张卡当前装备有「圣剑」装备魔法卡
function c59057152.eqcon2(e)
	local eg=e:GetHandler():GetEquipGroup()
	return eg and eg:IsExists(Card.IsSetCard,1,nil,0x207a)
end
-- ②起动效果的发动条件函数：要求装备有「圣剑」且自己怪兽区只有这张卡1只怪兽
function c59057152.spcon(e,tp,eg,ep,ev,re,r,rp)
	-- 判定装备有「圣剑」且自己场上怪兽总数为1
	return c59057152.eqcon2(e) and Duel.GetFieldGroupCount(tp,LOCATION_MZONE,0)==1
end
-- 特殊召唤过滤函数：判定是否为「圣骑士 莫德雷德」以外且能表侧守备特殊召唤的「圣骑士」怪兽
function c59057152.spfilter(c,e,tp)
	return c:IsSetCard(0x107a) and not c:IsCode(59057152) and c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP_DEFENSE)
end
-- ②起动效果的Target函数：检查怪兽区是否有空位且卡组存在可特召的「圣骑士」怪兽
function c59057152.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动可行性检查：确认自己怪兽区域至少有1个可用空位
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 确认自己卡组至少存在1只符合spfilter条件的怪兽
		and Duel.IsExistingMatchingCard(c59057152.spfilter,tp,LOCATION_DECK,0,1,nil,e,tp) end
	-- 设置连锁操作信息：预期从自己卡组特殊召唤1只怪兽（CATEGORY_SPECIAL_SUMMON；未同时设置装备魔法的CATEGORY_DESTROY操作信息）
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_DECK)
end
-- 破坏过滤函数：判定卡片是否为表侧表示的装备魔法卡
function c59057152.desfilter(c)
	return c:IsFaceup() and c:IsType(TYPE_EQUIP) and c:IsType(TYPE_SPELL)
end
-- ②起动效果的Operation函数：检查怪兽区空位后从卡组守备特召1只「圣骑士」怪兽，成功后再选自己场上1张装备魔法卡破坏（缺陷：未在e5的SetCategory中声明CATEGORY_DESTROY）
function c59057152.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 结算时若自己怪兽区域已无可用空位则直接终止处理
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	-- 向自己显示选择提示文字：请选择要特殊召唤的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让自己从卡组选择1只符合spfilter条件的怪兽
	local g=Duel.SelectMatchingCard(tp,c59057152.spfilter,tp,LOCATION_DECK,0,1,1,nil,e,tp)
	-- 若选中怪兽且成功以表侧守备表示特殊召唤到自己场上，则继续执行破坏装备魔法的处理
	if g:GetCount()>0 and Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP_DEFENSE)~=0 then
		-- 向自己显示选择提示文字：请选择要破坏的卡
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)  --"请选择要破坏的卡"
		-- 让自己从自己魔法与陷阱区域选择1张表侧表示的装备魔法卡
		local dg=Duel.SelectMatchingCard(tp,c59057152.desfilter,tp,LOCATION_SZONE,0,1,1,nil)
		-- 以效果原因破坏选中的装备魔法卡（真实缺陷[YGO402]：效果e5的SetCategory仅设置了CATEGORY_SPECIAL_SUMMON，漏写了CATEGORY_DESTROY，且sptg中也未设置CATEGORY_DESTROY的OperationInfo，会导致依赖破坏分类的连锁响应或效果判定遗漏如星尘龙等，应改为SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_DESTROY)并在sptg补设破坏操作信息）
		Duel.Destroy(dg,REASON_EFFECT)
	end
end
