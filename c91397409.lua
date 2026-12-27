--ペンギン勇者
-- 效果：
-- 调整＋调整以外的怪兽1只以上
-- 这个卡名的①③的效果1回合各能使用1次。
-- ①：这张卡同调召唤成功的场合才能发动。从卡组把1只「企鹅」怪兽里侧守备表示特殊召唤。
-- ②：只要这张卡在怪兽区域存在，自己场上的里侧守备表示怪兽不会成为对方的效果的对象。
-- ③：对方把怪兽的效果发动时才能发动。选自己场上1只里侧守备表示的水属性怪兽变成表侧守备表示。
function c91397409.initial_effect(c)
	-- 调整＋调整以外的怪兽1只以上（注册同调召唤手续：1只调整与1只以上非调整怪兽）。
	aux.AddSynchroProcedure(c,nil,aux.NonTuner(nil),1)
	c:EnableReviveLimit()
	-- 这个卡名的①③的效果1回合各能使用1次。①：这张卡同调召唤成功的场合才能发动。从卡组把1只「企鹅」怪兽里侧守备表示特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(91397409,0))  --"特殊召唤"
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_MSET)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetProperty(EFFECT_FLAG_DELAY)
	e1:SetCode(EVENT_SPSUMMON_SUCCESS)
	e1:SetCountLimit(1,91397409)
	e1:SetCondition(c91397409.spcon)
	e1:SetTarget(c91397409.sptg)
	e1:SetOperation(c91397409.spop)
	c:RegisterEffect(e1)
	-- ②：只要这张卡在怪兽区域存在，自己场上的里侧守备表示怪兽不会成为对方的效果的对象。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD)
	e2:SetCode(EFFECT_CANNOT_BE_EFFECT_TARGET)
	e2:SetProperty(EFFECT_FLAG_IGNORE_IMMUNE+EFFECT_FLAG_SET_AVAILABLE)
	e2:SetRange(LOCATION_MZONE)
	e2:SetTargetRange(LOCATION_MZONE,0)
	-- 设置②效果的适用对象条件：当前处于里侧守备表示的怪兽。
	e2:SetTarget(aux.TargetBoolFunction(Card.IsPosition,POS_FACEDOWN_DEFENSE))
	-- 设置②效果的判定值aux.tgoval：仅免疫对方效果的取对象，不影响自己的效果取对象。
	e2:SetValue(aux.tgoval)
	c:RegisterEffect(e2)
	-- ③：对方把怪兽的效果发动时才能发动。选自己场上1只里侧守备表示的水属性怪兽变成表侧守备表示。（注：第32行SetDescription误用Stringid索引0，详见第32行诊断注释）
	local e3=Effect.CreateEffect(c)
	-- 【真实脚本缺陷 / YGO261】非克隆效果e3（③变成表侧守备表示）与e1（①从卡组特殊召唤）共用了aux.Stringid(91397409,0)，导致客户端提示发动③效果时错误显示为“特殊召唤”；CDB存在未引用文本槽idx=1（str2='变成表侧'），疑似复制效果时忘记递增索引。正确思路：改为aux.Stringid(91397409,1)。
	e3:SetDescription(aux.Stringid(91397409,0))  --"特殊召唤"
	e3:SetType(EFFECT_TYPE_QUICK_O)
	e3:SetCode(EVENT_CHAINING)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCountLimit(1,91397410)
	e3:SetCondition(c91397409.poscon)
	e3:SetTarget(c91397409.postg)
	e3:SetOperation(c91397409.posop)
	c:RegisterEffect(e3)
end
-- 定义①效果的发动条件spcon：检查这张卡是否是通过同调召唤方式特殊召唤的。
function c91397409.spcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsSummonType(SUMMON_TYPE_SYNCHRO)
end
-- 定义①效果的筛选函数spfilter：判断卡片是否为「企鹅」字段（0x5a）怪兽，且能以里侧守备表示特殊召唤。
function c91397409.spfilter(c,e,tp)
	return c:IsSetCard(0x5a) and c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEDOWN_DEFENSE)
end
-- 定义①效果的目标检查函数sptg：检查自己怪兽区域是否有空位且卡组存在符合spfilter条件的怪兽。
function c91397409.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动条件检查：确认自己怪兽区域的可用空位数大于0。
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 发动条件检查：确认自己卡组存在至少1只符合spfilter条件的「企鹅」怪兽。
		and Duel.IsExistingMatchingCard(c91397409.spfilter,tp,LOCATION_DECK,0,1,nil,e,tp) end
	-- 设置本次连锁的操作信息：预计从自己卡组特殊召唤1只怪兽。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_DECK)
end
-- 定义①效果的处理函数spop：确认怪兽区域仍有空位后，从卡组选1只「企鹅」怪兽里侧守备表示特殊召唤并给对方确认。
function c91397409.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 若处理时自己怪兽区域已无空位，则直接结束处理。
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	-- 向控制者发送选择提示信息：“请选择要特殊召唤的卡”。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让控制者从自己卡组选择1只符合spfilter条件的「企鹅」怪兽。
	local g=Duel.SelectMatchingCard(tp,c91397409.spfilter,tp,LOCATION_DECK,0,1,1,nil,e,tp)
	if g:GetCount()>0 then
		-- 将选中的怪兽以里侧守备表示特殊召唤到自己场上。
		Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEDOWN_DEFENSE)
		-- 向对方玩家确认所特殊召唤的里侧守备表示怪兽。
		Duel.ConfirmCards(1-tp,g)
	end
end
-- 定义③效果的发动条件poscon：确认这张卡未处于战斗破坏确定状态，且是对方发动了怪兽效果。
function c91397409.poscon(e,tp,eg,ep,ev,re,r,rp)
	return not e:GetHandler():IsStatus(STATUS_BATTLE_DESTROYED) and rp==1-tp and re:IsActiveType(TYPE_MONSTER)
end
-- 定义③效果的筛选函数posfilter：判断卡片是否为里侧守备表示、水属性且可以改变表示形式的怪兽。
function c91397409.posfilter(c)
	return c:IsPosition(POS_FACEDOWN_DEFENSE) and c:IsAttribute(ATTRIBUTE_WATER) and c:IsCanChangePosition()
end
-- 定义③效果的目标检查函数postg：检查自己怪兽区域是否存在至少1只符合posfilter条件的怪兽。
function c91397409.postg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动条件检查：确认自己怪兽区域存在至少1只里侧守备表示且可改变表示形式的水属性怪兽。
	if chk==0 then return Duel.IsExistingMatchingCard(c91397409.posfilter,tp,LOCATION_MZONE,0,1,nil) end
end
-- 定义③效果的处理函数posop：从自己怪兽区域选1只符合posfilter条件的怪兽，显示选择提示动画后将其改为表侧守备表示。
function c91397409.posop(e,tp,eg,ep,ev,re,r,rp)
	-- 向控制者发送选择提示信息：“请选择要改变表示形式的怪兽”。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_POSCHANGE)  --"请选择要改变表示形式的怪兽"
	-- 让控制者从自己怪兽区域选择1只符合posfilter条件的怪兽。
	local g=Duel.SelectMatchingCard(tp,c91397409.posfilter,tp,LOCATION_MZONE,0,1,1,nil)
	if g:GetCount()>0 then
		-- 显示所选怪兽被选中的动画提示。
		Duel.HintSelection(g)
		-- 将选中的里侧守备表示怪兽变为表侧守备表示。
		Duel.ChangePosition(g,POS_FACEUP_DEFENSE)
	end
end
