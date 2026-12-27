--光波分光
-- 效果：
-- ①：自己场上的持有超量素材的「光波」超量怪兽被战斗或者对方的效果破坏送去自己墓地的场合，以那1只怪兽为对象才能发动。那只怪兽从墓地特殊召唤，把1只和那只怪兽同名的超量怪兽从额外卡组特殊召唤。
-- 【脚本缺陷/YGO259 确认】卡文限定「光波」超量怪兽（字段 0xe5），但脚本（c98905.filter）完全缺失字段校验（如 c:IsPreviousSetCard(0xe5) 或 c:IsSetCard(0xe5)），且未显式限定 c:IsType(TYPE_XYZ) 与原控制者 c:IsPreviousControler(tp)；导致任意持有超量素材的怪兽被破坏送墓都可能错误满足发动条件，应补全字段与类型等判定。
function c98905.initial_effect(c)
	-- ①：自己场上的持有超量素材的「光波」超量怪兽被战斗或者对方的效果破坏送去自己墓地的场合，以那1只怪兽为对象才能发动。那只怪兽从墓地特殊召唤，把1只和那只怪兽同名的超量怪兽从额外卡组特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_TO_GRAVE)
	e1:SetProperty(EFFECT_FLAG_DAMAGE_STEP+EFFECT_FLAG_DELAY+EFFECT_FLAG_CARD_TARGET)
	e1:SetTarget(c98905.target)
	e1:SetOperation(c98905.activate)
	c:RegisterEffect(e1)
end
-- 定义对象筛选函数 c98905.filter：检查破坏送墓的怪兽先前持有超量素材、当前位于自己墓地、因战斗或对方效果被破坏、可成为对象且可特召，并且额外卡组存在同名超量怪兽可供特召。【缺陷】缺失「光波」字段校验（0xe5），也未显式检查 c:IsPreviousControler(tp) 与 c:IsType(TYPE_XYZ)，会导致非「光波」超量怪兽被破坏送墓时也能被误选为对象。
function c98905.filter(c,e,tp)
	return c:GetPreviousOverlayCountOnField()~=0 and c:IsLocation(LOCATION_GRAVE) and c:IsControler(tp)
		and (c:IsReason(REASON_BATTLE) or c:IsReason(REASON_EFFECT) and c:GetReasonPlayer()==1-tp)
		and c:IsReason(REASON_DESTROY) and c:IsCanBeEffectTarget(e) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
		-- 检查自己额外卡组是否存在至少1张满足 c98905.spfilter 条件、与目标怪兽当前卡号同名的超量怪兽。
		and Duel.IsExistingMatchingCard(c98905.spfilter,tp,LOCATION_EXTRA,0,1,nil,e,tp,c:GetCode())
end
-- 定义额外卡组特召筛选函数 c98905.spfilter：筛选额外卡组中与参数 cd 同名、可被此效果特殊召唤且额外怪兽区/可用区域允许出场的超量怪兽。
function c98905.spfilter(c,e,tp,cd)
	-- 判定候选卡是否为超量怪兽、卡号等于目标怪兽的 cd、可以被此效果常规特殊召唤，且自己场上存在可从额外卡组特殊召唤该卡的空位。
	return c:IsType(TYPE_XYZ) and c:IsCode(cd) and c:IsCanBeSpecialSummoned(e,0,tp,false,false) and Duel.GetLocationCountFromEx(tp,tp,nil,c)>0
end
-- 定义发动条件与对象选择函数 c98905.target：连锁中校验对象合法性；发动检查时确认未受【青眼精灵龙】禁止同时特召2只以上怪兽的效果影响、自己主要怪兽区有空位，且事件组 eg 中存在符合 filter 的怪兽。
function c98905.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return eg:IsContains(chkc) and c98905.filter(chkc,e,tp) end
	-- 检测【青眼精灵龙】(59822133)的怪兽效果是否生效中。禁止双方同时特殊召唤2只以上怪兽
	if chk==0 then return not Duel.IsPlayerAffectedByEffect(tp,59822133)
		-- 检查自己场上的主要怪兽区域是否至少有1个空位（用于从墓地特殊召唤目标怪兽）。
		and Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and eg:IsExists(c98905.filter,1,nil,e,tp) end
	-- 向自己发送选择提示信息：“请选择要特殊召唤的卡”。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	local g=eg:FilterSelect(tp,c98905.filter,1,1,nil,e,tp)
	-- 将选中的那1只墓地怪兽设置为当前连锁的对象。
	Duel.SetTargetCard(g)
	-- 登记操作信息：声明本效果包含从已定对象 g 中特殊召唤 1 只怪兽的处理（CATEGORY_SPECIAL_SUMMON）。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,g,1,0,0)
end
-- 定义效果处理函数 c98905.activate：先检查怪兽区空位与对象联系，再用 SpecialSummonStep 先从墓地特召目标怪兽；若成功且仍有空位且未受【青眼精灵龙】限制，再从额外卡组选1只同名超量怪兽以 SpecialSummonStep 特召，最后统一 SpecialSummonComplete 完成同时特召。
function c98905.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 处理时再次检查自己场上的怪兽区是否还有空位；若无空位则直接终止处理。
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	-- 获取当前连锁的唯一对象怪兽 tc。
	local tc=Duel.GetFirstTarget()
	if not tc:IsRelateToEffect(e) then return end
	-- 检测【青眼精灵龙】(59822133)的怪兽效果是否生效中。禁止双方同时特殊召唤2只以上怪兽
	if Duel.SpecialSummonStep(tc,0,tp,tp,false,false,POS_FACEUP) and Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and not Duel.IsPlayerAffectedByEffect(tp,59822133) then
		-- 向自己发送选择提示信息：“请选择要特殊召唤的卡”。
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
		-- 从自己额外卡组中选择1只与 tc 当前卡号同名且满足 c98905.spfilter 的超量怪兽。
		local g=Duel.SelectMatchingCard(tp,c98905.spfilter,tp,LOCATION_EXTRA,0,1,1,nil,e,tp,tc:GetCode())
		if g:GetCount()>0 then
			-- 执行分步特殊召唤，将选中的额外卡组超量怪兽以表侧表示特殊召唤到自己场上。
			Duel.SpecialSummonStep(g:GetFirst(),0,tp,tp,false,false,POS_FACEUP)
		end
	end
	-- 结束所有分步特殊召唤，统一完成墓地怪兽与额外卡组超量怪兽的同时特殊召唤流程。
	Duel.SpecialSummonComplete()
end
