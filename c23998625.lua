--No.53 偽骸神 Heart－eartH
-- 效果：
-- 5星怪兽×3
-- ①：1回合1次，这张卡被选择作为攻击对象的场合发动。这张卡的攻击力直到回合结束时上升那只攻击怪兽的原本攻击力数值。
-- ②：场上的这张卡被战斗·效果破坏的场合，可以作为代替把这张卡1个超量素材取除。
-- ③：没有超量素材的这张卡被效果破坏送去墓地的场合发动。这张卡作为超量素材，从额外卡组把1只「No.92 伪骸神龙 心地心龙」当作超量召唤作特殊召唤。
function c23998625.initial_effect(c)
	-- 添加超量召唤手续：使用任意3只5星怪兽（nil表示无额外素材条件，等级5，数量3）作为超量素材（对应卡文「5星怪兽×3」）。
	aux.AddXyzProcedure(c,nil,5,3)
	c:EnableReviveLimit()
	-- ①：1回合1次，这张卡被选择作为攻击对象的场合发动。这张卡的攻击力直到回合结束时上升那只攻击怪兽的原本攻击力数值。（注：atkop中第50行存在YGO401真缺陷，SetReset缺少RESET_DISABLE）
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(23998625,0))  --"攻击上升"
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_F)
	e1:SetCode(EVENT_BE_BATTLE_TARGET)
	e1:SetCountLimit(1)
	e1:SetTarget(c23998625.atktg)
	e1:SetOperation(c23998625.atkop)
	c:RegisterEffect(e1)
	-- ②：场上的这张卡被战斗·效果破坏的场合，可以作为代替把这张卡1个超量素材取除。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_CONTINUOUS+EFFECT_TYPE_SINGLE)
	e2:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e2:SetCode(EFFECT_DESTROY_REPLACE)
	e2:SetRange(LOCATION_MZONE)
	e2:SetTarget(c23998625.reptg)
	c:RegisterEffect(e2)
	-- ③：没有超量素材的这张卡被效果破坏送去墓地的场合发动。这张卡作为超量素材，从额外卡组把1只「No.92 伪骸神龙 心地心龙」当作超量召唤作特殊召唤。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(23998625,1))  --"特殊召唤"
	e3:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e3:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_F)
	e3:SetCode(EVENT_DESTROYED)
	e3:SetCondition(c23998625.spcon)
	e3:SetTarget(c23998625.sptg)
	e3:SetOperation(c23998625.spop)
	c:RegisterEffect(e3)
end
-- 标记本卡为编号53的「No.」超量怪兽（aux.xyz_number[23998625]=53）。
aux.xyz_number[23998625]=53
-- ①效果的发动处理：必发效果chk==0返回true，并通过Duel.SetTargetCard将当前攻击怪兽设为本连锁的关联对象。
function c23998625.atktg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 把当前正在攻击的怪兽设为连锁关联对象（注：按官方FAQ，①效果不取对象，此处用SetTargetCard而非EFFECT_FLAG_CARD_TARGET仅用于记录并在效果处理时核对攻击怪兽是否仍在场）。
	Duel.SetTargetCard(Duel.GetAttacker())
end
-- ①效果处理：若自身与攻击怪兽均仍关联、自身表侧表示且攻击未被中止，则按攻击怪兽的原本攻击力给自己施加直到回合结束时的攻击力上升效果（注：第50行缺少RESET_DISABLE，属YGO401真缺陷）。
function c23998625.atkop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取本连锁发动时记录的那只攻击怪兽。
	local tc=Duel.GetFirstTarget()
	if c:IsRelateToEffect(e) and c:IsFaceup()
		and tc:IsRelateToEffect(e) and tc:IsAttackable() and not tc:IsStatus(STATUS_ATTACK_CANCELED) then
		local atk=tc:GetBaseAttack()
		-- 这张卡的攻击力直到回合结束时上升那只攻击怪兽的原本攻击力数值。（注：第50行SetReset缺少RESET_DISABLE，被临时无效结束后会错误回弹）
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_UPDATE_ATTACK)
		e1:SetValue(atk)
		-- 【真缺陷/YGO401】缺少RESET_DISABLE：本效果为仅作用于自身的攻击力变化效果（owner==handler）。按官方OCG FAQ 18191，自身攻守变化效果在受到无限泡影/效果遮蒙者等无效时适用消失且临时无效结束后不会恢复；而在ocgcore（card.cpp:1749-1750、field.cpp:2065-2066）中缺少RESET_DISABLE会导致该效果仅在STATUS_DISABLED期间被暂时压制（effect.cpp:76），临时无效结束后上升的攻击力会错误回弹。应在SetReset中补充+RESET_DISABLE。
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		c:RegisterEffect(e1)
	end
end
-- ②的破坏代替检查：chk==0时确认自身有可取除的1个超量素材、破坏原因是战斗或效果且本身并非已经被代替处理；满足则继续询问玩家是否代替。
function c23998625.reptg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then return c:CheckRemoveOverlayCard(tp,1,REASON_EFFECT)
		and c:IsReason(REASON_BATTLE+REASON_EFFECT) and not c:IsReason(REASON_REPLACE) end
	-- 向控制者tp询问是否适用这张卡的破坏代替效果（系统文本96）。
	if Duel.SelectEffectYesNo(tp,c,96) then
		c:RemoveOverlayCard(tp,1,1,REASON_EFFECT)
		return true
	else return false end
end
-- ③效果发动条件：这张卡从怪兽区域因效果破坏送去墓地，且在场上离场前超量素材数量为0。
function c23998625.spcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	return c:IsPreviousLocation(LOCATION_MZONE) and c:IsReason(REASON_EFFECT)
		and c:GetPreviousOverlayCountOnField()==0 and c:IsLocation(LOCATION_GRAVE)
end
-- ③效果的额外卡组过滤函数：筛选卡号为97403510（「No.92 伪骸神龙 心地心龙」）、自身可成为其超量素材、可被超量召唤特殊召唤且存在可用额外怪兽区/主要怪兽区格子的怪兽。
function c23998625.spfilter(c,e,tp)
	return c:IsCode(97403510) and e:GetHandler():IsCanBeXyzMaterial(c)
		-- 确认该「No.92 伪骸神龙 心地心龙」可以被玩家tp当作超量召唤作特殊召唤，且存在可用的出场位置（GetLocationCountFromEx）。
		and c:IsCanBeSpecialSummoned(e,SUMMON_TYPE_XYZ,tp,false,false) and Duel.GetLocationCountFromEx(tp,tp,nil,c)>0
end
-- ③效果的发动检查与信息登记：要求自身满足必须成为超量素材的限制检查且额外卡组存在可特殊召唤的「No.92 伪骸神龙 心地心龙」，随后登记特殊召唤与离开墓地信息。
function c23998625.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 在chk==0阶段执行aux.MustMaterialCheck，确认没有限制自身不能用于本次超量素材的效果冲突。
	if chk==0 then return aux.MustMaterialCheck(e:GetHandler(),tp,EFFECT_MUST_BE_XMATERIAL)
		-- 确认额外卡组中至少存在1只满足spfilter的「No.92 伪骸神龙 心地心龙」。
		and Duel.IsExistingMatchingCard(c23998625.spfilter,tp,LOCATION_EXTRA,0,1,nil,e,tp) end
	-- 登记从额外卡组特殊召唤1只怪兽的操作信息（CATEGORY_SPECIAL_SUMMON）。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA)
	-- 登记本卡将离开墓地的操作信息（CATEGORY_LEAVE_GRAVE，用于屋敷童等墓地干预检测）。
	Duel.SetOperationInfo(0,CATEGORY_LEAVE_GRAVE,e:GetHandler(),1,tp,0)
end
-- ③效果处理：确认自身仍关联且满足素材限制后，从额外卡组找到符合条件的「No.92 伪骸神龙 心地心龙」，将自身叠放为其超量素材并当作超量召唤特殊召唤，最后完成正规召唤手续标记。
function c23998625.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 若这张卡已不再与本效果关联（如被移出墓地），或不满足EFFECT_MUST_BE_XMATERIAL限制检查，则终止处理。
	if not c:IsRelateToEffect(e) or not aux.MustMaterialCheck(c,tp,EFFECT_MUST_BE_XMATERIAL) then return end
	-- 从额外卡组取得第一张满足spfilter条件的「No.92 伪骸神龙 心地心龙」。
	local tc=Duel.GetFirstMatchingCard(c23998625.spfilter,tp,LOCATION_EXTRA,0,nil,e,tp)
	if tc then
		local cg=Group.FromCards(c)
		tc:SetMaterial(cg)
		-- 将仅含墓地中的这张卡的卡片组cg叠放作为「No.92 伪骸神龙 心地心龙」的超量素材。
		Duel.Overlay(tc,cg)
		-- 将「No.92 伪骸神龙 心地心龙」当作超量召唤（SUMMON_TYPE_XYZ）以表侧表示特殊召唤到tp场上。
		Duel.SpecialSummon(tc,SUMMON_TYPE_XYZ,tp,tp,false,false,POS_FACEUP)
		tc:CompleteProcedure()
	end
end
