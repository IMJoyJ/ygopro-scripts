--アマゾネス女帝
-- 效果：
-- 「亚马逊女王」＋「亚马逊」怪兽
-- ①：只要这张卡在怪兽区域存在，这张卡以外的自己场上的「亚马逊」卡不会被战斗·效果破坏。
-- ②：自己的「亚马逊」怪兽向守备表示怪兽攻击的场合，给与对方为攻击力超过那个守备力的数值的战斗伤害。
-- ③：融合召唤的表侧表示的这张卡因对方的效果从场上离开的场合或者被战斗破坏的场合才能发动。从自己的手卡·卡组·墓地选1只「亚马逊女王」特殊召唤。
function c4591250.initial_effect(c)
	c:EnableReviveLimit()
	-- 设置融合召唤手续：「亚马逊女王」(15951532)＋「亚马逊」(0x4)怪兽1只，允许替代融合素材
	aux.AddFusionProcCodeFun(c,15951532,aux.FilterBoolFunction(Card.IsFusionSetCard,0x4),1,true,true)
	-- ①：只要这张卡在怪兽区域存在，这张卡以外的自己场上的「亚马逊」卡不会被战斗·效果破坏。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_INDESTRUCTABLE_BATTLE)
	e1:SetRange(LOCATION_MZONE)
	e1:SetTargetRange(LOCATION_ONFIELD,0)
	e1:SetTarget(c4591250.indtg)
	e1:SetValue(1)
	c:RegisterEffect(e1)
	local e2=e1:Clone()
	e2:SetCode(EFFECT_INDESTRUCTABLE_EFFECT)
	c:RegisterEffect(e2)
	-- ②：自己的「亚马逊」怪兽向守备表示怪兽攻击的场合，给与对方为攻击力超过那个守备力的数值的战斗伤害。
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_FIELD)
	e3:SetCode(EFFECT_PIERCE)
	e3:SetRange(LOCATION_MZONE)
	e3:SetTargetRange(LOCATION_MZONE,0)
	-- 为②效果设置适用目标过滤函数：仅限「亚马逊」(0x4)怪兽
	e3:SetTarget(aux.TargetBoolFunction(Card.IsSetCard,0x4))
	c:RegisterEffect(e3)
	-- ③：融合召唤的表侧表示的这张卡因对方的效果从场上离开的场合或者被战斗破坏的场合才能发动。从自己的手卡·卡组·墓地选1只「亚马逊女王」特殊召唤。
	local e4=Effect.CreateEffect(c)
	e4:SetDescription(aux.Stringid(4591250,0))
	-- 【缺陷/YGO402,YGO316】SetCategory 分类严重错误：e4 的实际效果是从手卡·卡组·墓地特殊召唤「亚马逊女王」，完全没有伤害效果，但此处错误写成 CATEGORY_DAMAGE（疑似复制模板残留）且漏标 CATEGORY_SPECIAL_SUMMON，与第54行 SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,...) 直接冲突。实际影响：灰流丽、神之警告等依赖 SetCategory 检测特殊召唤的效果可能无法正确响应或判定。正确写法应为：e4:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e4:SetCategory(CATEGORY_DAMAGE)
	e4:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e4:SetCode(EVENT_LEAVE_FIELD)
	e4:SetProperty(EFFECT_FLAG_DAMAGE_STEP+EFFECT_FLAG_DELAY)
	e4:SetCondition(c4591250.spcon)
	e4:SetTarget(c4591250.sptg)
	e4:SetOperation(c4591250.spop)
	c:RegisterEffect(e4)
end
-- 定义①效果（及复制的②抗性效果）的适用目标过滤函数：己方场上这张卡以外的「亚马逊」(0x4)卡
function c4591250.indtg(e,c)
	return c:IsSetCard(0x4) and c~=e:GetHandler()
end
-- 定义③效果的发动条件函数：这张卡须为融合召唤而来、离场前为表侧表示，且因战斗破坏或对方效果而离场
function c4591250.spcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	return c:IsSummonType(SUMMON_TYPE_FUSION)
		and (c:IsReason(REASON_BATTLE) or (c:GetReasonPlayer()==1-tp and c:IsReason(REASON_EFFECT)))
		and c:IsPreviousPosition(POS_FACEUP)
end
-- 定义③效果的特召过滤函数：卡号为「亚马逊女王」(15951532)且可以正常特殊召唤
function c4591250.filter(c,e,tp)
	return c:IsCode(15951532) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- 定义③效果的发动检查与操作信息函数：校验自己怪兽区空位及手卡·卡组·墓地是否存在可特召的「亚马逊女王」
function c4591250.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查发动合法性（chk==0）：确认自己怪兽区至少有1个空位
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 并确认自己手卡·卡组·墓地至少存在1只满足 filter 的「亚马逊女王」
		and Duel.IsExistingMatchingCard(c4591250.filter,tp,LOCATION_HAND+LOCATION_DECK+LOCATION_GRAVE,0,1,nil,e,tp) end
	-- 设置从自己手卡·卡组·墓地特殊召唤1只怪兽的操作信息（【缺陷/YGO316】此处声明了 CATEGORY_SPECIAL_SUMMON，但第30行 e4:SetCategory 错写为 CATEGORY_DAMAGE 而漏标该分类，需修正为 e4:SetCategory(CATEGORY_SPECIAL_SUMMON)）
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_HAND+LOCATION_DECK+LOCATION_GRAVE)
end
-- 定义③效果的处理函数：确认空位后从手卡·卡组·墓地选1只「亚马逊女王」表侧特殊召唤
function c4591250.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 若自己怪兽区已无空位则中止处理
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	-- 向己方发送选择提示：请选择要特殊召唤的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 从自己手卡·卡组·墓地选择1只满足 filter 且不受王家长眠之谷影响的「亚马逊女王」
	local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(c4591250.filter),tp,LOCATION_HAND+LOCATION_DECK+LOCATION_GRAVE,0,1,1,nil,e,tp)
	if g:GetCount()>0 then
		-- 将选中的「亚马逊女王」以表侧表示特殊召唤到自己场上
		Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)
	end
end
