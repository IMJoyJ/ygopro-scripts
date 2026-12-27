--機皇帝スキエル∞
-- 效果：
-- 这张卡不能通常召唤，用自身的效果才能特殊召唤。
-- ①：自己场上的表侧表示怪兽被效果破坏送去墓地时才能发动。手卡的这张卡特殊召唤。
-- ②：1回合1次，以对方场上1只同调怪兽为对象才能发动。那只对方同调怪兽给这张卡装备。
-- ③：这个攻击力上升自身的效果装备的怪兽的攻击力数值，其他的自己怪兽不能攻击宣言。
-- ④：把给自身装备的1只自己怪兽送去墓地才能发动。这个回合这张卡可以直接攻击。
function c31930787.initial_effect(c)
	c:EnableReviveLimit()
	-- 这张卡不能通常召唤，用自身的效果才能特殊召唤。（通过 EnableReviveLimit 及不可无效、不可复制的 EFFECT_SPSUMMON_CONDITION 设值为 0 实现。）
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e1:SetCode(EFFECT_SPSUMMON_CONDITION)
	e1:SetValue(0)
	c:RegisterEffect(e1)
	-- ①：自己场上的表侧表示怪兽被效果破坏送去墓地时才能发动。手卡的这张卡特殊召唤。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(31930787,0))  --"特殊召唤"
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_TO_GRAVE)
	e2:SetRange(LOCATION_HAND)
	e2:SetCondition(c31930787.spcon)
	e2:SetTarget(c31930787.sptg)
	e2:SetOperation(c31930787.spop)
	c:RegisterEffect(e2)
	-- 其他的自己怪兽不能攻击宣言。
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_FIELD)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCode(EFFECT_CANNOT_ATTACK_ANNOUNCE)
	e3:SetTargetRange(LOCATION_MZONE,0)
	e3:SetTarget(c31930787.antarget)
	c:RegisterEffect(e3)
	-- ②：1回合1次，以对方场上1只同调怪兽为对象才能发动。那只对方同调怪兽给这张卡装备。③：这个攻击力上升自身的效果装备的怪兽的攻击力数值。（注：e4 省略了 SetCategory(CATEGORY_EQUIP)，属轻微元数据缺失，不影响核心装备结算。）
	local e4=Effect.CreateEffect(c)
	e4:SetDescription(aux.Stringid(31930787,1))  --"装备同调怪兽"
	e4:SetType(EFFECT_TYPE_IGNITION)
	e4:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e4:SetRange(LOCATION_MZONE)
	e4:SetCountLimit(1)
	e4:SetTarget(c31930787.eqtg)
	e4:SetOperation(c31930787.eqop)
	c:RegisterEffect(e4)
	-- ④：把给自身装备的1只自己怪兽送去墓地才能发动。这个回合这张卡可以直接攻击。【缺陷提示】dircon 缺少无法进入战斗阶段校验（YGO400）；另 dcfilter 漏检控制者 IsControler(tp)，若对方怪兽被对方效果装备给自身可能被误作代价送墓。
	local e5=Effect.CreateEffect(c)
	e5:SetDescription(aux.Stringid(31930787,2))  --"直接攻击"
	e5:SetType(EFFECT_TYPE_IGNITION)
	e5:SetRange(LOCATION_MZONE)
	e5:SetCondition(c31930787.dircon)
	e5:SetCost(c31930787.dircost)
	e5:SetOperation(c31930787.dirop)
	-- 【真实缺陷 / YGO400】本起动效果为纯战阶临时效果，dircon 仅判断 Duel.GetCurrentPhase()==PHASE_MAIN1，未校验先攻第1回合（非 DUEL_ATTACK_FIRST_TURN）及玩家受 EFFECT_CANNOT_BP 影响无法进入战斗阶段的情况（ocgcore processor.cpp:2083、field.cpp:3671-3675）。这会导致无法进战阶时仍可送墓装备怪兽空发本效果。正确思路：在 dircon 中补充 Duel.IsAbleToEnterBP()（同时保留 PHASE_MAIN1 判定）。
	c:RegisterEffect(e5)
end
-- 过滤函数：筛选原控制者为自己、之前在怪兽区表侧表示、因效果破坏（REASON_DESTROY+REASON_EFFECT = 0x41）送去墓地的怪兽。
function c31930787.filter(c,tp)
	return c:IsType(TYPE_MONSTER) and bit.band(c:GetReason(),0x41)==0x41 and c:IsPreviousControler(tp)
		and c:IsPreviousLocation(LOCATION_MZONE) and c:IsPreviousPosition(POS_FACEUP)
end
-- ①效果发动条件函数：校验被送去墓地的卡组 eg 中存在符合 filter 的怪兽。
function c31930787.spcon(e,tp,eg,ep,ev,re,r,rp)
	return eg:IsExists(c31930787.filter,1,nil,tp)
end
-- ①效果发动检查函数：校验自己怪兽区有空位且手卡的自身满足特殊召唤检查（注：此处传入 nolimit=true 而 spop 传入 false，因自身从手卡特召无苏生限制差异，属轻微参数不一致）。
function c31930787.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 校验自己怪兽区至少有1个空位。
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and e:GetHandler():IsCanBeSpecialSummoned(e,0,tp,true,true) end
	-- 登记将手卡的自身特殊召唤的操作信息。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,0,0)
end
-- ①效果处理函数：确认自身仍与效果关联后，无视召唤条件表侧特殊召唤自身并完成正规召唤程序标记。
function c31930787.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) then return end
	-- 以无视召唤条件（nocheck=true）的方式将自身表侧特殊召唤到自己场上，成功则执行 CompleteProcedure。
	if Duel.SpecialSummon(c,0,tp,tp,true,false,POS_FACEUP)~=0 then
		c:CompleteProcedure()
	end
end
-- ③效果的攻击限制目标函数：排除自身，使其他的自己怪兽全部不能攻击宣言。
function c31930787.antarget(e,c)
	return c~=e:GetHandler()
end
-- 过滤函数：筛选对方场上表侧表示、同调怪兽且控制权可转移的怪兽。
function c31930787.eqfilter(c)
	return c:IsFaceup() and c:IsType(TYPE_SYNCHRO) and c:IsAbleToChangeControler()
end
-- ②效果取对象与检查函数：校验自己魔陷区有空位且对方场上存在符合 eqfilter 的可取对象同调怪兽，并选择1只为对象。
function c31930787.eqtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(1-tp) and c31930787.eqfilter(chkc) end
	-- 校验自己魔陷区至少有1个空位可供装备。
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_SZONE)>0
		-- 校验对方怪兽区至少存在1只符合 eqfilter 且可成为对象的同调怪兽。
		and Duel.IsExistingTarget(c31930787.eqfilter,tp,0,LOCATION_MZONE,1,nil) end
	-- 向自己发送选择提示：请选择要装备的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)  --"请选择要装备的卡"
	-- 从对方怪兽区选择1只表侧表示的同调怪兽作为装备对象。
	local g=Duel.SelectTarget(tp,c31930787.eqfilter,tp,0,LOCATION_MZONE,1,1,nil)
end
-- 装备限制函数：限定该装备卡只能装备给创建该效果的机皇帝 神空∞ 自身。
function c31930787.eqlimit(e,c)
	return e:GetOwner()==c
end
-- ②效果处理函数：确认对象仍为表侧怪兽且与效果关联后，以保持表侧表示的方式将其作为自己的装备卡装备给自身，绑定装备限制，并在其原本攻击力大于0时附加对应的攻击力上升效果。
function c31930787.eqop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取发动时指定的对方同调怪兽对象。
	local tc=Duel.GetFirstTarget()
	if tc:IsFaceup() and tc:IsRelateToEffect(e) and tc:IsType(TYPE_MONSTER) then
		local atk=tc:GetTextAttack()
		if atk<0 then atk=0 end
		-- 以控制者 tp、up=false（保留表侧表示）将该同调怪兽装备给自身；失败则返回。
		if not Duel.Equip(tp,tc,c,false) then return end
		-- 绑定装备限制 EFFECT_EQUIP_LIMIT，使装备卡仅在装备于自身时合法存在。
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetProperty(EFFECT_FLAG_OWNER_RELATE)
		e1:SetCode(EFFECT_EQUIP_LIMIT)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD)
		e1:SetValue(c31930787.eqlimit)
		tc:RegisterEffect(e1)
		if atk>0 then
			-- ③：这个攻击力上升自身的效果装备的怪兽的攻击力数值。（以原本攻击力 tc:GetTextAttack() 作为加成值，注册于装备卡上的 EFFECT_TYPE_EQUIP 效果，并标记无视免疫与关联 owner。）
			local e2=Effect.CreateEffect(c)
			e2:SetType(EFFECT_TYPE_EQUIP)
			e2:SetProperty(EFFECT_FLAG_IGNORE_IMMUNE+EFFECT_FLAG_OWNER_RELATE)
			e2:SetCode(EFFECT_UPDATE_ATTACK)
			e2:SetReset(RESET_EVENT+RESETS_STANDARD)
			e2:SetValue(atk)
			tc:RegisterEffect(e2)
		end
	end
end
-- ④效果发动条件函数：校验处于主要阶段1且自身尚未拥有直接攻击效果。【缺陷】未校验能否进入战斗阶段（YGO400）。
function c31930787.dircon(e,tp,eg,ep,ev,re,r,rp)
	-- 仅判定当前阶段为主要阶段1且自身无 EFFECT_DIRECT_ATTACK。【真实缺陷 / YGO400】漏检 Duel.IsAbleToEnterBP()，导致先攻第1回合或无法进入战斗阶段时仍可发动；正确思路应补充 Duel.IsAbleToEnterBP() 检查。
	return Duel.GetCurrentPhase()==PHASE_MAIN1 and not e:GetHandler():IsHasEffect(EFFECT_DIRECT_ATTACK)
end
-- ④效果代价过滤函数：筛选原本类型为怪兽且可作为代价送去墓地的装备卡。【次要缺陷】未检查 c:IsControler(tp)，与卡文「自己怪兽」相比可能误允许送墓对方控制在对方魔陷区的装备怪兽。
function c31930787.dcfilter(c)
	return bit.band(c:GetOriginalType(),TYPE_MONSTER)~=0 and c:IsAbleToGraveAsCost()
end
-- ④效果发动代价函数：检查并从自身装备卡组中选择1张符合 dcfilter 的卡作为代价送去墓地。
function c31930787.dircost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():GetEquipGroup():IsExists(c31930787.dcfilter,1,nil) end
	-- 向自己发送选择提示：请选择要送去墓地的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)  --"请选择要送去墓地的卡"
	local g=e:GetHandler():GetEquipGroup():FilterSelect(tp,c31930787.dcfilter,1,1,nil)
	-- 将选中的装备卡以代价原因（REASON_COST）送去墓地。
	Duel.SendtoGrave(g,REASON_COST)
end
-- ④效果处理函数：确认自身表侧表示且与效果关联后，为自身赋予持续至回合结束的直接攻击效果。
function c31930787.dirop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsFacedown() or not c:IsRelateToEffect(e) then return end
	-- 这个回合这张卡可以直接攻击。（以 EFFECT_TYPE_SINGLE 注册 EFFECT_DIRECT_ATTACK 至回合结束。）
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_DIRECT_ATTACK)
	e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
	c:RegisterEffect(e1,true)
end
