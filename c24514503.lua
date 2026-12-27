--心を凍らせるスノークリスタル
-- 效果：
-- 这个卡名的①③的效果1回合各能使用1次。
-- ①：这张卡在手卡存在，自己场上的怪兽数量比对方场上的怪兽少2只以上的场合才能发动。这张卡特殊召唤。
-- ②：场上的这张卡不会被效果破坏。
-- ③：以对方场上1只效果怪兽为对象才能发动。那只怪兽的效果无效。
local s,id,o=GetID()
-- 初始化卡片效果：注册①手卡起动特召、②不会被效果破坏、③起动取对象无效对方效果怪兽三个效果。
function s.initial_effect(c)
	-- ①：这张卡在手卡存在，自己场上的怪兽数量比对方场上的怪兽少2只以上的场合才能发动。这张卡特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetRange(LOCATION_HAND)
	e1:SetCountLimit(1,id)
	e1:SetCondition(s.spcon)
	e1:SetTarget(s.sptg)
	e1:SetOperation(s.spop)
	c:RegisterEffect(e1)
	-- ②：场上的这张卡不会被效果破坏。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_SINGLE)
	e2:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e2:SetCode(EFFECT_INDESTRUCTABLE_EFFECT)
	e2:SetRange(LOCATION_MZONE)
	e2:SetValue(1)
	c:RegisterEffect(e2)
	-- ③：以对方场上1只效果怪兽为对象才能发动。那只怪兽的效果无效。
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_IGNITION)
	e3:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e3:SetCategory(CATEGORY_DISABLE)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCountLimit(1,id+o)
	e3:SetTarget(s.distg)
	e3:SetOperation(s.disop)
	c:RegisterEffect(e3)
end
-- ①效果的发动条件函数：检查对方怪兽区数量减去自己怪兽区数量是否大于等于2。
function s.spcon(e,tp,eg,ep,ev,re,r,rp)
	-- 计算对方场上怪兽数量减去自己场上怪兽数量，判断是否为2以上。
	return Duel.GetFieldGroupCount(1-tp,LOCATION_MZONE,0)-Duel.GetFieldGroupCount(tp,LOCATION_MZONE,0)>=2
end
-- ①效果的 Target 函数：检查自己怪兽区是否有空位且这张卡能否被特殊召唤，并设置操作信息。
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	-- 检查自己怪兽区是否存在可用空格。
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and c:IsCanBeSpecialSummoned(e,0,tp,false,false) end
	-- 设置操作信息：预计特殊召唤这张卡本身（CATEGORY_SPECIAL_SUMMON）。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,c,1,0,0)
end
-- ①效果的 Operation 函数：若这张卡仍与效果关联则表侧表示特殊召唤到自己场上。
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsRelateToEffect(e) then
		-- 将这张卡以表侧表示特殊召唤到自己场上。
		Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)
	end
end
-- ③效果的 Target 函数：检查并选择对方场上1只表侧表示未被无效的效果怪兽作为对象，设置无效操作信息。
function s.distg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- 校验已选对象 chkc 是否为对方怪兽区可被无效的效果怪兽。
	if chkc then return chkc:IsControler(1-tp) and chkc:IsLocation(LOCATION_MZONE) and aux.NegateEffectMonsterFilter(chkc) end
	-- 检查对方怪兽区是否存在至少1只可被无效的效果怪兽。
	if chk==0 then return Duel.IsExistingTarget(aux.NegateEffectMonsterFilter,tp,0,LOCATION_MZONE,1,nil) end
	-- 向操作玩家发出提示信息：请选择要无效的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DISABLE)  --"请选择要无效的卡"
	-- 让玩家从对方怪兽区选择1只可被无效的效果怪兽作为对象。
	local g=Duel.SelectTarget(tp,aux.NegateEffectMonsterFilter,tp,0,LOCATION_MZONE,1,1,nil)
	-- 设置操作信息：预计无效目标怪兽 g 的效果（CATEGORY_DISABLE）。
	Duel.SetOperationInfo(0,CATEGORY_DISABLE,g,1,0,0)
end
-- ③效果的 Operation 函数：若对象仍与效果关联、为表侧表示怪兽且可被本效果无效，则对其赋予 EFFECT_DISABLE 与 EFFECT_DISABLE_EFFECT。【缺陷警告 YGO307】：e2 缺少 SetValue(RESET_TURN_SET)。
function s.disop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取发动时指定的对象怪兽。
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) and tc:IsFaceup() and tc:IsType(TYPE_MONSTER) and tc:IsCanBeDisabledByEffect(e) then
		-- 赋予对象怪兽 EFFECT_DISABLE（无效化怪兽自身效果），重置条件为离场/里侧等标准重置。
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_DISABLE)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD)
		tc:RegisterEffect(e1)
		-- 那只怪兽的效果无效。（赋予 EFFECT_DISABLE_EFFECT 使该怪兽发动的效果也无效，但缺少 SetValue(RESET_TURN_SET) 存在引擎重置缺陷）。
		local e2=Effect.CreateEffect(e:GetHandler())
		e2:SetType(EFFECT_TYPE_SINGLE)
		-- 设置效果代码为 EFFECT_DISABLE_EFFECT。【真实缺陷 YGO307】：此处缺少 e2:SetValue(RESET_TURN_SET)。据 ocgcore/processor.cpp:2067,4115，怪兽发动效果时引擎派生的 EFFECT_DISABLE_CHAIN 直接以 deffect->get_value() 作为 reset_flag；缺省值为 0，若目标怪兽在发动效果后同一连锁内变为里侧表示，派生的无效化效果不会随 RESET_TURN_SET 重置，会导致本应正常处理的效果被错误无效。
		e2:SetCode(EFFECT_DISABLE_EFFECT)
		e2:SetReset(RESET_EVENT+RESETS_STANDARD)
		tc:RegisterEffect(e2)
	end
end
