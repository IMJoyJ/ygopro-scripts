--極星霊リョースアールヴ
-- 效果：
-- 这张卡召唤成功时，选择这张卡以外的自己场上表侧表示存在的1只怪兽才能发动。选择的怪兽的等级以下的1只名字带有「极星」的怪兽从手卡特殊召唤。
function c40666140.initial_effect(c)
	-- 这张卡召唤成功时，选择这张卡以外的自己场上表侧表示存在的1只怪兽才能发动。选择的怪兽的等级以下的1只名字带有「极星」的怪兽从手卡特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(40666140,0))  --"特殊召唤"
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetCode(EVENT_SUMMON_SUCCESS)
	e1:SetTarget(c40666140.sptg)
	e1:SetOperation(c40666140.spop)
	c:RegisterEffect(e1)
end
-- 筛选自己场上表侧表示、拥有等级且存在可从手卡特殊召唤的等级以下「极星」怪兽的目标怪兽。
function c40666140.filter(c,e,tp)
	local lv=c:GetLevel()
	-- 检查卡片为表侧表示、等级大于0，且自己手卡存在可被特殊召唤的等级在其以下的「极星」怪兽。
	return c:IsFaceup() and lv>0 and Duel.IsExistingMatchingCard(c40666140.filter2,tp,LOCATION_HAND,0,1,nil,lv,e,tp)
end
-- 筛选手卡中等级在指定值以下、卡名带有「极星」且可以被特殊召唤的怪兽。
function c40666140.filter2(c,lv,e,tp)
	return c:IsSetCard(0x42) and c:IsLevelBelow(lv) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- 效果①的目标处理函数：检查转对象校验、发动条件，选择自己场上此卡以外1只表侧表示怪兽作为对象并登记特殊召唤操作信息。
function c40666140.sptg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- 【缺陷/YGO304】对象转移校验缺少自身排除（chkc~=e:GetHandler()），与同函数 chk==0 及 SelectTarget 中排除 e:GetHandler() 不一致；若连锁中发生暗迁士等转移对象效果，可能被非法转移至本卡自身，违背卡文“这张卡以外”。应改为：if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(tp) and chkc~=e:GetHandler() and c40666140.filter(chkc,e,tp) end。
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(tp) and c40666140.filter(chkc,e,tp) end
	-- 检查自己主要怪兽区是否存在至少1个空位。
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 检查自己场上除这张卡以外是否存在可成为对象且满足 filter 条件的怪兽。
		and Duel.IsExistingTarget(c40666140.filter,tp,LOCATION_MZONE,0,1,e:GetHandler(),e,tp) end
	-- 向自己玩家发送选择提示：“请选择表侧表示的卡”。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)  --"请选择表侧表示的卡"
	-- 让自己玩家选择自己场上除这张卡以外的1只满足 filter 条件的怪兽作为效果对象。
	local g=Duel.SelectTarget(tp,c40666140.filter,tp,LOCATION_MZONE,0,1,1,e:GetHandler(),e,tp)
	-- 设置操作信息：预计从自己手卡特殊召唤1只怪兽。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_HAND)
end
-- 效果①的结算处理函数：确认怪兽区空位与对象有效性后，从手卡选择并特殊召唤1只等级在对象怪兽等级以下的「极星」怪兽。
function c40666140.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 如果自己场上主要怪兽区已没有空位，则终止处理。
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	-- 获取本次连锁取对象的那只怪兽。
	local tc=Duel.GetFirstTarget()
	if not tc:IsRelateToEffect(e) or tc:IsFacedown() then return end
	-- 向自己玩家发送选择提示：“请选择要特殊召唤的卡”。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让自己玩家从手卡选择1只等级在对象怪兽等级以下且可被特殊召唤的「极星」怪兽。
	local sg=Duel.SelectMatchingCard(tp,c40666140.filter2,tp,LOCATION_HAND,0,1,1,nil,tc:GetLevel(),e,tp)
	if sg:GetCount()>0 then
		-- 将选中的「极星」怪兽以表侧表示特殊召唤到自己场上。
		Duel.SpecialSummon(sg,0,tp,tp,false,false,POS_FACEUP)
	end
end
