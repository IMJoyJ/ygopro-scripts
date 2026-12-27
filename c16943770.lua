--幻獣機エアロスバード
-- 效果：
-- ①：1回合1次，把「幻兽机 航空飞鸟」以外的自己墓地1只「幻兽机」怪兽除外才能发动。在自己场上把1只「幻兽机衍生物」（机械族·风·3星·攻/守0）特殊召唤。
-- ②：这张卡的等级上升自己场上的「幻兽机衍生物」的等级的合计数值。
-- ③：只要自己场上有衍生物存在，这张卡不会被战斗·效果破坏。
function c16943770.initial_effect(c)
	-- ②：这张卡的等级上升自己场上的「幻兽机衍生物」的等级的合计数值。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCode(EFFECT_UPDATE_LEVEL)
	e1:SetValue(c16943770.lvval)
	c:RegisterEffect(e1)
	-- ③：只要自己场上有衍生物存在，这张卡不会被战斗·效果破坏。（此处先注册不会被战斗破坏效果e2，随后通过Clone复制并改为不会被效果破坏e3）
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_SINGLE)
	e2:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCode(EFFECT_INDESTRUCTABLE_BATTLE)
	-- 设置永续效果生效条件为aux.tkfcon：仅在自己场上存在至少1个衍生物时生效
	e2:SetCondition(aux.tkfcon)
	e2:SetValue(1)
	c:RegisterEffect(e2)
	local e3=e2:Clone()
	e3:SetCode(EFFECT_INDESTRUCTABLE_EFFECT)
	c:RegisterEffect(e3)
	-- ①：1回合1次，把「幻兽机 航空飞鸟」以外的自己墓地1只「幻兽机」怪兽除外才能发动。在自己场上把1只「幻兽机衍生物」（机械族·风·3星·攻/守0）特殊召唤。
	local e4=Effect.CreateEffect(c)
	e4:SetDescription(aux.Stringid(16943770,0))  --"特殊召唤"
	e4:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_TOKEN)
	e4:SetType(EFFECT_TYPE_IGNITION)
	e4:SetRange(LOCATION_MZONE)
	e4:SetCountLimit(1)
	e4:SetCost(c16943770.spcost)
	e4:SetTarget(c16943770.sptg)
	e4:SetOperation(c16943770.spop)
	c:RegisterEffect(e4)
end
-- ②效果等级提升数值计算函数：返回自己场上所有「幻兽机衍生物」(31533705)的等级总和
function c16943770.lvval(e,c)
	local tp=c:GetControler()
	-- 获取自己怪兽区中所有卡号为31533705（幻兽机衍生物）的卡片并计算其当前等级合计值
	return Duel.GetMatchingGroup(Card.IsCode,tp,LOCATION_MZONE,0,nil,31533705):GetSum(Card.GetLevel)
end
-- ①效果发动代价过滤函数：筛选用于作为cost除外的自己墓地「幻兽机」卡片（缺TYPE_MONSTER限制，见第41行缺陷）
function c16943770.cfilter(c)
	-- [真实脚本缺陷 YGO264] 卡文限定除外「幻兽机 航空飞鸟」以外的自己墓地1只「幻兽机」怪兽，但此处仅判定c:IsSetCard(0x101b)而缺少c:IsType(TYPE_MONSTER)；一旦墓地中存在或后续扩充「幻兽机」字段的魔法·陷阱卡，将被错误允许作为cost除外；正确思路：补充c:IsType(TYPE_MONSTER)
	return c:IsSetCard(0x101b) and not c:IsCode(16943770) and c:IsAbleToRemoveAsCost()
end
-- ①效果发动代价函数：检查自己墓地是否存在满足cfilter条件的卡，选择1张并表侧除外作为cost
function c16943770.spcost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动前检查自己墓地是否存在至少1张满足cfilter条件的卡
	if chk==0 then return Duel.IsExistingMatchingCard(c16943770.cfilter,tp,LOCATION_GRAVE,0,1,nil) end
	-- 向玩家发送“请选择要除外的卡”的选择提示信息
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)  --"请选择要除外的卡"
	-- 让玩家从自己墓地中挑选1张满足cfilter条件的卡
	local g=Duel.SelectMatchingCard(tp,c16943770.cfilter,tp,LOCATION_GRAVE,0,1,1,nil)
	-- 将选中的卡片表侧表示除外以支付发动cost
	Duel.Remove(g,POS_FACEUP,REASON_COST)
end
-- ①效果目标函数：检查自己怪兽区是否有空位且能够特殊召唤符合条件的「幻兽机衍生物」
function c16943770.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己主要怪兽区是否存在可用空格
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 检查玩家是否可以特殊召唤「幻兽机衍生物」（31533705/机械族·风·3星·攻守0）
		and Duel.IsPlayerCanSpecialSummonMonster(tp,31533705,0x101b,TYPES_TOKEN_MONSTER,0,0,3,RACE_MACHINE,ATTRIBUTE_WIND) end
	-- 声明本次效果包含特殊召唤1个衍生物的操作信息
	Duel.SetOperationInfo(0,CATEGORY_TOKEN,nil,1,0,0)
	-- 声明本次效果包含特殊召唤1只怪兽的操作信息
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,0,0)
end
-- ①效果处理函数：确认有空位且可特殊召唤后，生成「幻兽机衍生物」(16943771)并表侧表示特殊召唤到自己场上
function c16943770.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 处理时再次检查自己主要怪兽区是否还有空位，若无则结束处理
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	-- 处理时再次确认可以特殊召唤「幻兽机衍生物」（机械族·风·3星·攻守0）
	if Duel.IsPlayerCanSpecialSummonMonster(tp,31533705,0x101b,TYPES_TOKEN_MONSTER,0,0,3,RACE_MACHINE,ATTRIBUTE_WIND) then
		-- 创建「幻兽机衍生物」实体（此处使用16943771作为本卡专属衍生物异画卡号）
		local token=Duel.CreateToken(tp,16943771)
		-- 将创建的衍生物以表侧表示特殊召唤到自己场上
		Duel.SpecialSummon(token,0,tp,tp,false,false,POS_FACEUP)
	end
end
