--幻獣機ハリアード
-- 效果：
-- 1回合1次，为让这张卡以外的卡的效果发动而让自己场上的怪兽被解放时，把1只「幻兽机衍生物」（机械族·风·3星·攻/守0）特殊召唤。这张卡的等级上升自己场上的「幻兽机衍生物」的等级的合计数值。只要自己场上有衍生物存在，这张卡不会被战斗以及效果破坏。此外，1回合1次，把1只衍生物解放才能发动。从手卡把1只名字带有「幻兽机」的怪兽特殊召唤。
function c20368763.initial_effect(c)
	-- 这张卡的等级上升自己场上的「幻兽机衍生物」的等级的合计数值。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCode(EFFECT_UPDATE_LEVEL)
	e1:SetValue(c20368763.lvval)
	c:RegisterEffect(e1)
	-- 只要自己场上有衍生物存在，这张卡不会被战斗以及效果破坏。（注：此效果为不会被战斗破坏，e3克隆后补充不会被效果破坏）
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_SINGLE)
	e2:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCode(EFFECT_INDESTRUCTABLE_BATTLE)
	-- 设置永续条件aux.tkfcon：只有自己场上存在至少1只衍生物时，此抗破坏效果才生效。
	e2:SetCondition(aux.tkfcon)
	e2:SetValue(1)
	c:RegisterEffect(e2)
	local e3=e2:Clone()
	e3:SetCode(EFFECT_INDESTRUCTABLE_EFFECT)
	c:RegisterEffect(e3)
	-- 1回合1次，为让这张卡以外的卡的效果发动而让自己场上的怪兽被解放时，把1只「幻兽机衍生物」（机械族·风·3星·攻/守0）特殊召唤。
	local e4=Effect.CreateEffect(c)
	e4:SetDescription(aux.Stringid(20368763,0))  --"特殊召唤Token"
	e4:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_TOKEN)
	e4:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_F)
	e4:SetProperty(EFFECT_FLAG_DAMAGE_STEP+EFFECT_FLAG_DAMAGE_CAL)
	e4:SetCode(EVENT_RELEASE)
	e4:SetRange(LOCATION_MZONE)
	e4:SetCountLimit(1)
	e4:SetCondition(c20368763.spcon)
	e4:SetTarget(c20368763.sptg)
	e4:SetOperation(c20368763.spop)
	c:RegisterEffect(e4)
	-- 此外，1回合1次，把1只衍生物解放才能发动。从手卡把1只名字带有「幻兽机」的怪兽特殊召唤。
	local e5=Effect.CreateEffect(c)
	e5:SetDescription(aux.Stringid(20368763,1))  --"特殊召唤"
	e5:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e5:SetType(EFFECT_TYPE_IGNITION)
	e5:SetRange(LOCATION_MZONE)
	e5:SetCountLimit(1)
	e5:SetCost(c20368763.spcost2)
	e5:SetTarget(c20368763.sptg2)
	e5:SetOperation(c20368763.spop2)
	c:RegisterEffect(e5)
end
-- 等级增益计算函数：获取这张卡的控制者tp，返回其怪兽区所有「幻兽机衍生物」（卡号31533705）的当前等级总和。
function c20368763.lvval(e,c)
	local tp=c:GetControler()
	-- 筛选自己怪兽区卡号为31533705（「幻兽机衍生物」）的全部卡片并求其等级总和。
	return Duel.GetMatchingGroup(Card.IsCode,tp,LOCATION_MZONE,0,nil,31533705):GetSum(Card.GetLevel)
end
-- 解放事件筛选函数：判定被解放的卡此前是否位于tp的怪兽区（LOCATION_MZONE）、此前控制者是否为tp，且离开原因为支付代价（REASON_COST）。
function c20368763.cfilter(c,tp)
	return c:IsPreviousLocation(LOCATION_MZONE) and c:IsPreviousControler(tp) and c:IsReason(REASON_COST)
end
-- 衍生物特召的发动条件：要求存在引发解放的效果re、该效果来源卡不是这张卡自身、re属于入连锁发动的效果（0x7f0），且解放的卡组eg中存在符合cfilter条件的自己场上怪兽。
function c20368763.spcon(e,tp,eg,ep,ev,re,r,rp)
	-- [风格建议/YGO109] 非功能缺陷（与引擎完全等价）：经核查 ocgcore effect.h:183-184 与 libeffect.cpp:544-550，EFFECT_TYPES_CHAIN_LINK = ACTIVATE(0x10)|FLIP(0x20)|IGNITION(0x40)|TRIGGER_O(0x80)|QUICK_O(0x100)|TRIGGER_F(0x200)|QUICK_F(0x400) = 0x7f0，re:IsHasType(0x7f0) 与 re:IsActivated() 逻辑完全一致，建议改用 re:IsActivated() 以提升可读性。
	return re and re:GetHandler()~=e:GetHandler() and re:IsHasType(0x7f0) and eg:IsExists(c20368763.cfilter,1,nil,tp)
end
-- 必发诱发效果的目标函数：因是必发效果故发动检查始终返回true，并登记衍生物与特殊召唤的操作信息。
function c20368763.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 登记操作信息：预计产生1只衍生物（CATEGORY_TOKEN）。
	Duel.SetOperationInfo(0,CATEGORY_TOKEN,nil,1,0,0)
	-- 登记操作信息：预计特殊召唤1只怪兽（CATEGORY_SPECIAL_SUMMON）。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,0,0)
end
-- 衍生物特召的结算函数：若自己怪兽区有空位且满足特召「幻兽机衍生物」的条件，则生成并表侧表示特殊召唤1只「幻兽机衍生物」。
function c20368763.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 检查自己怪兽区是否还有可用空位，若没有则直接结束处理。
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	-- 检查自己是否可以将「幻兽机衍生物」（31533705，幻兽机字段，机械族·风·3星·攻守0）以表侧表示特殊召唤。
	if Duel.IsPlayerCanSpecialSummonMonster(tp,31533705,0x101b,TYPES_TOKEN_MONSTER,0,0,3,RACE_MACHINE,ATTRIBUTE_WIND) then
		-- 创建卡号为20368764的衍生物实体（对应鹞式狮豹兽卡图版的幻兽机衍生物，视同卡号31533705）。
		local token=Duel.CreateToken(tp,20368764)
		-- 将创建的衍生物以表侧表示特殊召唤到自己场上。
		Duel.SpecialSummon(token,0,tp,tp,false,false,POS_FACEUP)
	end
end
-- 代价解放筛选函数：卡片须为衍生物（TYPE_TOKEN），且要么场上已有空位（ft>0），要么该衍生物位于tp的主要怪兽区（序号<5）以腾出可用空位。
function c20368763.spcfilter(c,ft,tp)
	return c:IsType(TYPE_TOKEN)
		and (ft>0 or (c:IsControler(tp) and c:GetSequence()<5))
end
-- 手卡特召效果的代价函数：计算可用怪兽区格数ft，检查并选择解放1只符合spcfilter条件的衍生物作为发动代价。
function c20368763.spcost2(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 获取自己场上当前可用的怪兽区空位数ft。
	local ft=Duel.GetLocationCount(tp,LOCATION_MZONE)
	-- 检查阶段（chk==0）判定ft>-1（即使格子已满，只要能解放主要怪兽区1只衍生物也可腾出1格）且存在可解放的符合条件衍生物。
	if chk==0 then return ft>-1 and Duel.CheckReleaseGroup(tp,c20368763.spcfilter,1,nil,ft,tp) end
	-- 让玩家从符合spcfilter条件的衍生物中选择1只准备解放。
	local g=Duel.SelectReleaseGroup(tp,c20368763.spcfilter,1,1,nil,ft,tp)
	-- 以支付代价原因（REASON_COST）将所选衍生物解放。
	Duel.Release(g,REASON_COST)
end
-- 特召目标筛选函数：判定卡片是否为名字带有「幻兽机」（字段0x101b）且能被此效果特殊召唤的怪兽。
function c20368763.spfilter(c,e,tp)
	return c:IsSetCard(0x101b) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- 手卡特召效果的目标函数：检查手卡是否存在可特召的「幻兽机」怪兽，并登记手卡特殊召唤操作信息。
function c20368763.sptg2(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查阶段（chk==0）判定自己手卡中是否存在至少1只满足spfilter条件的「幻兽机」怪兽。
	if chk==0 then return Duel.IsExistingMatchingCard(c20368763.spfilter,tp,LOCATION_HAND,0,1,nil,e,tp) end
	-- 登记操作信息：预计从自己手卡特殊召唤1只怪兽。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_HAND)
end
-- 手卡特召效果的结算函数：若怪兽区仍有空位，则从手卡选择1只「幻兽机」怪兽并表侧表示特殊召唤。
function c20368763.spop2(e,tp,eg,ep,ev,re,r,rp)
	-- 检查自己怪兽区是否还有可用空位，若没有则直接结束处理。
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	-- 向自己发送选择提示：请选择要特殊召唤的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让玩家从自己手卡中选择1只满足spfilter条件的「幻兽机」怪兽。
	local g=Duel.SelectMatchingCard(tp,c20368763.spfilter,tp,LOCATION_HAND,0,1,1,nil,e,tp)
	if g:GetCount()>0 then
		-- 将选中的「幻兽机」怪兽以表侧表示特殊召唤到自己场上。
		Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)
	end
end
