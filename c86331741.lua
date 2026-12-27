--ガガガガマジシャン
-- 效果：
-- 4星怪兽×2
-- 这个卡名的①的效果1回合只能使用1次。
-- ①：把这张卡1个超量素材取除，以「我我我我魔术师」以外的自己墓地1只超量怪兽为对象才能发动。那只怪兽效果无效特殊召唤。
-- ②：有这张卡在作为超量素材中的「未来皇 霍普」超量怪兽得到以下效果。
-- ●把这张卡2个超量素材取除，以自己场上1只超量怪兽为对象才能发动。直到回合结束时，那只怪兽的攻击力变成4000，效果无效化。
function c86331741.initial_effect(c)
	c:EnableReviveLimit()
	-- 添加超量召唤素材手续：4星怪兽×2
	aux.AddXyzProcedure(c,nil,4,2)
	-- 这个卡名的①的效果1回合只能使用1次。①：把这张卡1个超量素材取除，以「我我我我魔术师」以外的自己墓地1只超量怪兽为对象才能发动。那只怪兽效果无效特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(86331741,0))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCountLimit(1,86331741)
	e1:SetCost(c86331741.spcost)
	e1:SetTarget(c86331741.sptg)
	e1:SetOperation(c86331741.spop)
	c:RegisterEffect(e1)
	-- ②：有这张卡在作为超量素材中的「未来皇 霍普」超量怪兽得到以下效果。●把这张卡2个超量素材取除，以自己场上1只超量怪兽为对象才能发动。直到回合结束时，那只怪兽的攻击力变成4000，效果无效化。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(86331741,1))  --"攻击力变成4000（我我我我魔术师）"
	e2:SetCategory(CATEGORY_ATKCHANGE+CATEGORY_DISABLE)
	e2:SetType(EFFECT_TYPE_XMATERIAL+EFFECT_TYPE_IGNITION)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetCondition(c86331741.atkcon)
	e2:SetCost(c86331741.atkcost)
	e2:SetTarget(c86331741.atktg)
	e2:SetOperation(c86331741.atkop)
	c:RegisterEffect(e2)
end
-- ①效果的发动代价：检查并取除这张卡的1个超量素材
function c86331741.spcost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():CheckRemoveOverlayCard(tp,1,REASON_COST) end
	e:GetHandler():RemoveOverlayCard(tp,1,1,REASON_COST)
end
-- 筛选己方墓地中「我我我我魔术师」以外、可被当前效果特殊召唤的超量怪兽
function c86331741.spfilter(c,e,tp)
	return c:IsType(TYPE_XYZ) and not c:IsCode(86331741) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- ①效果的对象转移校验与发动条件检查
function c86331741.sptg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_GRAVE) and chkc:IsControler(tp) and c86331741.spfilter(chkc,e,tp) end
	-- 检查己方主要怪兽区是否有至少1个空位
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 检查己方墓地是否存在可成为对象并特殊召唤的指定超量怪兽
		and Duel.IsExistingTarget(c86331741.spfilter,tp,LOCATION_GRAVE,0,1,nil,e,tp) end
	-- 提示己方玩家选择要特殊召唤的卡片
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 从己方墓地选择1只符合条件的超量怪兽作为对象
	local g=Duel.SelectTarget(tp,c86331741.spfilter,tp,LOCATION_GRAVE,0,1,1,nil,e,tp)
	-- 声明特殊召唤该对象卡的操作信息
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,g,1,0,0)
end
-- ①效果的处理：分步特殊召唤目标超量怪兽并永久无效其场上效果
function c86331741.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取发动时选定的对象怪兽
	local tc=Duel.GetFirstTarget()
	-- 若目标仍与效果保持联系，以表侧表示分步特殊召唤到己方场上
	if tc:IsRelateToEffect(e) and Duel.SpecialSummonStep(tc,0,tp,tp,false,false,POS_FACEUP) then
		-- 给特召的超量怪兽施加不可无效的 EFFECT_DISABLE（离场或变里侧时重置）
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_DISABLE)
		e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD)
		tc:RegisterEffect(e1,true)
		-- 给特召的超量怪兽施加不可无效的 EFFECT_DISABLE_EFFECT（配合 RESET_TURN_SET 在变里侧时重置），并完成特殊召唤流程；随后注册②赋予「未来皇 霍普」超量怪兽的素材效果
		local e2=Effect.CreateEffect(c)
		e2:SetType(EFFECT_TYPE_SINGLE)
		e2:SetCode(EFFECT_DISABLE_EFFECT)
		e2:SetValue(RESET_TURN_SET)
		e2:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e2:SetReset(RESET_EVENT+RESETS_STANDARD)
		tc:RegisterEffect(e2,true)
	end
	-- 完成分步特殊召唤流程，触发召唤相关时点
	Duel.SpecialSummonComplete()
end
-- ②素材效果的适用条件：拥有此效果的超量怪兽须是「未来皇 霍普」字段的超量怪兽
function c86331741.atkcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	return c:IsSetCard(0x207f) and c:IsType(TYPE_XYZ)
end
-- ②赋予效果的发动代价：检查并取除该超量怪兽的2个超量素材
function c86331741.atkcost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():CheckRemoveOverlayCard(tp,2,REASON_COST) end
	e:GetHandler():RemoveOverlayCard(tp,2,2,REASON_COST)
end
-- 筛选己方场上表侧表示的超量怪兽（攻击力不为4000或效果尚未被无效）
function c86331741.atkfilter(c)
	-- 判断卡片是否为表侧超量怪兽且满足攻击力不为4000或未被无效化
	return c:IsFaceup() and c:IsType(TYPE_XYZ) and (not c:IsAttack(4000) or aux.NegateMonsterFilter(c))
end
-- ②赋予效果的对象转移校验、发动检查与选对象处理
function c86331741.atktg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(tp) and c86331741.atkfilter(chkc) end
	-- 检查己方主要怪兽区是否存在可成为对象的表侧超量怪兽
	if chk==0 then return Duel.IsExistingTarget(c86331741.atkfilter,tp,LOCATION_MZONE,0,1,nil) end
	-- 提示己方玩家选择表侧表示的卡片
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)  --"请选择表侧表示的卡"
	-- 从己方主要怪兽区选择1只满足条件的超量怪兽作为对象
	local g=Duel.SelectTarget(tp,c86331741.atkfilter,tp,LOCATION_MZONE,0,1,1,nil)
end
-- ②赋予效果的处理：直到回合结束时将目标攻击力变为4000并无效化效果
function c86331741.atkop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取发动时选定的对象怪兽
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) and tc:IsFaceup() then
		-- 直到回合结束时，那只怪兽的攻击力变成4000
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_SET_ATTACK_FINAL)
		e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		e1:SetValue(4000)
		tc:RegisterEffect(e1)
		-- 直到回合结束时，给那只怪兽施加不可无效的 EFFECT_DISABLE（效果无效化）
		local e2=Effect.CreateEffect(c)
		e2:SetType(EFFECT_TYPE_SINGLE)
		e2:SetCode(EFFECT_DISABLE)
		e2:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e2:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		tc:RegisterEffect(e2)
		-- 直到回合结束时，给那只怪兽施加不可无效的 EFFECT_DISABLE_EFFECT（但漏写了 SetValue(RESET_TURN_SET)）
		local e3=Effect.CreateEffect(c)
		e3:SetType(EFFECT_TYPE_SINGLE)
		-- 【脚本缺陷/YGO307】单卡无效化效果 e3 (EFFECT_DISABLE_EFFECT) 缺少 e3:SetValue(RESET_TURN_SET)。经核查 ocgcore processor.cpp（2067/4115行），发动效果时派生的 EFFECT_DISABLE_CHAIN 会直接使用 deffect->get_value() 作为重置标志；缺少该值会导致目标怪兽发动效果后若被月之书等变成里侧表示，e3 本身虽重置但已派生的 EFFECT_DISABLE_CHAIN 不会随 RESET_TURN_SET 重置，使其效果仍被错误无效。应参照本卡 spop 中 e2 的写法补上 e3:SetValue(RESET_TURN_SET)
		e3:SetCode(EFFECT_DISABLE_EFFECT)
		e3:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e3:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		tc:RegisterEffect(e3)
	end
end
