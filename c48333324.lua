--RUM－ヌメロン・フォース
-- 效果：
-- ①：以自己场上1只超量怪兽为对象才能发动。和那只自己怪兽相同种族而阶级高1阶的1只「混沌No.」怪兽在作为对象的怪兽上面重叠当作超量召唤从额外卡组特殊召唤。那之后，这个效果特殊召唤的怪兽以外的场上的全部表侧表示的卡的效果无效化。
function c48333324.initial_effect(c)
	-- ①：以自己场上1只超量怪兽为对象才能发动。和那只自己怪兽相同种族而阶级高1阶的1只「混沌No.」怪兽在作为对象的怪兽上面重叠当作超量召唤从额外卡组特殊召唤。那之后，这个效果特殊召唤的怪兽以外的场上的全部表侧表示的卡的效果无效化。（缺陷：第66行 EFFECT_DISABLE_EFFECT 缺少 SetValue(RESET_TURN_SET)，见 id 24）
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetTarget(c48333324.target)
	e1:SetOperation(c48333324.activate)
	c:RegisterEffect(e1)
end
-- 发动对象过滤函数（filter1）：筛选自己场上表侧表示的超量怪兽，且存在符合升阶条件的「混沌No.」及满足必须作为超量素材的检查。
function c48333324.filter1(c,e,tp)
	local rk=c:GetRank()
	return c:IsFaceup() and c:IsType(TYPE_XYZ)
		-- 检查自己额外卡组中是否存在满足 filter2（同种族、阶级+1、「混沌No.」）的可升阶怪兽。
		and Duel.IsExistingMatchingCard(c48333324.filter2,tp,LOCATION_EXTRA,0,1,nil,e,tp,c,rk+1,c:GetRace(),c:GetCode())
		-- 检查候选怪兽 c 是否满足 EFFECT_MUST_BE_XMATERIAL（必须作为超量素材）限制。
		and aux.MustMaterialCheck(c,tp,EFFECT_MUST_BE_XMATERIAL)
end
-- 升阶目标过滤函数（filter2）：特判排除原卡号6165656（CNo.88 除非对象为48995978 No.88），筛选同种族、阶级匹配、「混沌No.」字段、可叠放且有额外怪兽区空位的超量怪兽。
function c48333324.filter2(c,e,tp,mc,rk,rc,code)
	if c:GetOriginalCode()==6165656 and code~=48995978 then return false end
	return c:IsRank(rk) and c:IsRace(rc) and c:IsSetCard(0x1048) and mc:IsCanBeXyzMaterial(c)
		-- 检查目标怪兽是否可以当作超量召唤特殊召唤，且将原超量怪兽 mc 移出后的额外卡组可用格子数大于0。
		and c:IsCanBeSpecialSummoned(e,SUMMON_TYPE_XYZ,tp,false,false) and Duel.GetLocationCountFromEx(tp,tp,mc,c)>0
end
-- 发动对象/操作信息函数：校验并选择自己场上1只满足 filter1 的超量怪兽为对象，登记从额外卡组特殊召唤的操作信息。
function c48333324.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsControler(tp) and chkc:IsLocation(LOCATION_MZONE) and c48333324.filter1(chkc,e,tp) end
	-- 发动前检查（chk==0）：确认自己主要/额外怪兽区存在至少1只满足 filter1 且可成为对象的怪兽。
	if chk==0 then return Duel.IsExistingTarget(c48333324.filter1,tp,LOCATION_MZONE,0,1,nil,e,tp) end
	-- 向 tp 发送选择提示信息：“请选择效果的对象”。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)  --"请选择效果的对象"
	-- 让 tp 选择自己场上1只满足 filter1 的怪兽作为本效果的对象。
	Duel.SelectTarget(tp,c48333324.filter1,tp,LOCATION_MZONE,0,1,1,nil,e,tp)
	-- 向当前连锁登记从 tp 额外卡组特殊召唤1只怪兽（CATEGORY_SPECIAL_SUMMON）的操作信息。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA)
end
-- 效果处理函数：确认对象仍合法并执行升阶超量召唤（保留原素材并叠放对象），再以 BreakEffect 分段无效化场上除此怪兽外的全部表侧表示卡的效果（缺陷：e2 缺少 SetValue(RESET_TURN_SET)）。
function c48333324.activate(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取发动时指定的第一个对象怪兽 tc。
	local tc=Duel.GetFirstTarget()
	-- 处理时再次确认对象 tc 满足必须作为超量素材的检查。
	if not aux.MustMaterialCheck(tc,tp,EFFECT_MUST_BE_XMATERIAL) then return end
	if tc:IsFacedown() or not tc:IsRelateToEffect(e) or tc:IsControler(1-tp) or tc:IsImmuneToEffect(e) then return end
	-- 向 tp 发送选择提示信息：“请选择要特殊召唤的卡”。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 从 tp 额外卡组选择1只满足 filter2（同种族、阶级+1）的「混沌No.」怪兽作为升阶目标。
	local g=Duel.SelectMatchingCard(tp,c48333324.filter2,tp,LOCATION_EXTRA,0,1,1,nil,e,tp,tc,tc:GetRank()+1,tc:GetRace(),tc:GetCode())
	local sc=g:GetFirst()
	if sc then
		local mg=tc:GetOverlayGroup()
		if mg:GetCount()~=0 then
			-- 若原对象怪兽 tc 带有超量素材 mg，则将其全部转移叠放到新怪兽 sc 下。
			Duel.Overlay(sc,mg)
		end
		sc:SetMaterial(Group.FromCards(tc))
		-- 将原对象怪兽 tc 自身叠放到新怪兽 sc 下作为超量素材。
		Duel.Overlay(sc,Group.FromCards(tc))
		-- 将 sc 当作超量召唤（SUMMON_TYPE_XYZ）以表侧表示特殊召唤到 tp 场上。
		Duel.SpecialSummon(sc,SUMMON_TYPE_XYZ,tp,tp,false,false,POS_FACEUP)
		sc:CompleteProcedure()
		-- 获取场上除此升阶特召的怪兽 sc 以外的全部表侧表示卡片组 g1。
		local g1=Duel.GetMatchingGroup(Card.IsFaceup,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,sc)
		if c:IsStatus(STATUS_LEAVE_CONFIRMED) then
			g1:RemoveCard(c)
		end
		if g1:GetCount()>0 then
			-- 调用 Duel.BreakEffect() 使后续的全场效果无效化处理与前面的超量召唤视为不同时处理。
			Duel.BreakEffect()
		end
		-- 从 g1 中筛选出当前可以被无效化的卡片组 ng（通过 aux.NegateAnyFilter）。
		local ng=g1:Filter(aux.NegateAnyFilter,nil)
		local nc=ng:GetFirst()
		while nc do
			-- 那之后，这个效果特殊召唤的怪兽以外的场上的全部表侧表示的卡的效果无效化。
			local e1=Effect.CreateEffect(c)
			e1:SetType(EFFECT_TYPE_SINGLE)
			e1:SetCode(EFFECT_DISABLE)
			e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
			e1:SetReset(RESET_EVENT+RESETS_STANDARD)
			nc:RegisterEffect(e1)
			local e2=e1:Clone()
			-- [真实缺陷 YGO307] 克隆自 e1 的单卡无效效果 e2（EFFECT_DISABLE_EFFECT）未调用 e2:SetValue(RESET_TURN_SET)。核实 ocgcore（processor.cpp:2067/4115）可知，引擎在生成 EFFECT_DISABLE_CHAIN 时使用 reset_flag = RESET_EVENT | deffect->get_value()，缺少 RESET_TURN_SET 会导致该值默认为 0，当被无效怪兽在连锁中变为里侧表示时无法正确重置其连锁效果的无效状态。正确做法应补充 e2:SetValue(RESET_TURN_SET)。
			e2:SetCode(EFFECT_DISABLE_EFFECT)
			nc:RegisterEffect(e2)
			if nc:IsType(TYPE_TRAPMONSTER) then
				local e3=e1:Clone()
				e3:SetCode(EFFECT_DISABLE_TRAPMONSTER)
				nc:RegisterEffect(e3)
			end
			nc=ng:GetNext()
		end
	end
end
