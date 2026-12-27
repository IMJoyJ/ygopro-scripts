--終刻竜機ⅩⅡ－ドラスティア
-- 效果：
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：以自己场上1张「终刻」卡为对象才能发动。那张卡破坏，这张卡从手卡特殊召唤。那之后，可以从卡组把1张装备魔法卡给这张卡装备。
-- ②：自己·对方回合，这张卡有装备卡装备的场合才能发动。把持有和这张卡的等级相同数值的阶级的1只机械族·风属性超量怪兽当作超量召唤从额外卡组特殊召唤，把这张卡以及这张卡的装备卡全部作为那超量素材。
local s,id,o=GetID()
-- 卡片初始化函数：注册①效果(e1：手卡起动破坏终刻卡并特召自身且可装备魔法)与②效果(e2：二速当作超量召唤机械族·风属性超量怪兽)
function s.initial_effect(c)
	-- ①：以自己场上1张「终刻」卡为对象才能发动。那张卡破坏，这张卡从手卡特殊召唤。那之后，可以从卡组把1张装备魔法卡给这张卡装备。（含卡名1回合1次限制）
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))  --"特殊召唤"
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_DESTROY)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_HAND)
	e1:SetCountLimit(1,id)
	e1:SetTarget(s.sptg)
	e1:SetOperation(s.spop)
	c:RegisterEffect(e1)
	-- ②：自己·对方回合，这张卡有装备卡装备的场合才能发动。把持有和这张卡的等级相同数值的阶级的1只机械族·风属性超量怪兽当作超量召唤从额外卡组特殊召唤，把这张卡以及这张卡的装备卡全部作为那超量素材。（含卡名1回合1次限制）
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))  --"超量召唤"
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_FREE_CHAIN)
	e2:SetRange(LOCATION_MZONE)
	e2:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_END_PHASE)
	e2:SetCountLimit(1,id+o)
	e2:SetCondition(s.xyzcon)
	e2:SetTarget(s.xyztg)
	e2:SetOperation(s.xyzop)
	c:RegisterEffect(e2)
end
-- ①效果破坏对象过滤函数：检查自己场上的卡是否为表侧表示的「终刻」卡(0x1d2)且破坏后能腾出主要怪兽区格子
function s.desfilter(c,tp)
	-- 确认卡片为表侧表示、属于「终刻」字段(0x1d2)，并且假设该卡离场后主要怪兽区可用格子数大于0
	return c:IsFaceup() and c:IsSetCard(0x1d2) and Duel.GetMZoneCount(tp,c)>0
end
-- ①效果(e1)的发动目标与操作信息：检查自身可特殊召唤且自己场上存在可作为对象的「终刻」卡，选中1张并声明破坏与特殊召唤分类
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	local c=e:GetHandler()
	if chkc then return chkc:IsLocation(LOCATION_ONFIELD) and chkc:IsControler(tp) and s.desfilter(chkc,tp) end
	if chk==0 then return c:IsCanBeSpecialSummoned(e,0,tp,false,false)
		-- 确认自己场上存在至少1张满足破坏条件的「终刻」卡作为效果对象
		and Duel.IsExistingTarget(s.desfilter,tp,LOCATION_ONFIELD,0,1,nil,tp) end
	-- 向发动玩家(tp)发送提示信息，引导其选择要破坏的卡(HINTMSG_DESTROY)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)  --"请选择要破坏的卡"
	-- 让发动玩家(tp)选择自己场上1张满足条件的「终刻」卡作为效果对象
	local g=Duel.SelectTarget(tp,s.desfilter,tp,LOCATION_ONFIELD,0,1,1,nil,tp)
	-- 设置当前连锁的操作信息：声明将破坏所选对象卡(g)(CATEGORY_DESTROY)
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,1,0,0)
	-- 设置当前连锁的操作信息：声明将特殊召唤手卡的这张卡自身(c)(CATEGORY_SPECIAL_SUMMON)
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,c,1,0,0)
end
-- 装备魔法过滤函数：检查卡组中的卡是否为装备魔法(TYPE_EQUIP)、能否装备给指定怪兽ec、满足唯一性限制且未被禁止
function s.eqfilter(c,ec,tp)
	return c:IsType(TYPE_EQUIP) and c:CheckEquipTarget(ec) and c:CheckUniqueOnField(tp,LOCATION_SZONE) and not c:IsForbidden()
end
-- ①效果(e1)的效果处理：若对象仍与连锁相关且被破坏，则将自身从手卡特殊召唤；成功后可中断处理并从卡组选1张装备魔法给自身装备
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取当前连锁的唯一对象卡(tc)
	local tc=Duel.GetFirstTarget()
	-- 检查对象卡仍与当前连锁相关(IsRelateToChain)，并执行破坏(REASON_EFFECT)确认成功
	if tc:IsRelateToChain() and Duel.Destroy(tc,REASON_EFFECT)~=0 then
		-- 检查手卡的这张卡仍与当前连锁相关，并以表侧表示特殊召唤到自己场上
		if c:IsRelateToChain() and Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)~=0
			-- 检查自己卡组中是否存在至少1张可装备给这张卡的装备魔法卡
			and Duel.IsExistingMatchingCard(s.eqfilter,tp,LOCATION_DECK,0,1,nil,c,tp)
			-- 检查自己魔陷区仍有空位(GetLocationCount>0)，并询问玩家是否从卡组装备1张装备魔法卡
			and Duel.GetLocationCount(tp,LOCATION_SZONE)>0 and Duel.SelectYesNo(tp,aux.Stringid(id,2)) then  --"是否装备装备卡？"
			-- 中断当前效果处理(BreakEffect)，使后续装备操作视为与特殊召唤不同时发生（对应卡文“那之后”）
			Duel.BreakEffect()
			-- 向发动玩家(tp)发送提示信息，引导其选择要装备的卡(HINTMSG_EQUIP)
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)  --"请选择要装备的卡"
			-- 让发动玩家(tp)从卡组选择1张满足条件的装备魔法卡
			local g=Duel.SelectMatchingCard(tp,s.eqfilter,tp,LOCATION_DECK,0,1,1,nil,c,tp)
			local ec=g:GetFirst()
			-- 若成功选中装备魔法卡(ec)，则将其装备给这张卡(c)
			if ec then Duel.Equip(tp,ec,c) end
		end
	end
end
-- ②效果(e2)的发动条件：自身装备有至少1张装备卡，且所有装备卡都可以作为超量素材(Card.IsCanOverlay)
function s.xyzcon(e,tp,eg,ep,ev,re,r,rp)
	local g=e:GetHandler():GetEquipGroup()
	-- 确认装备组数量大于0，并且不存在任何不能作为超量素材的装备卡
	return g:GetCount()>0 and not g:IsExists(aux.NOT(Card.IsCanOverlay),1,nil)
end
-- ②效果超量怪兽过滤函数：检查额外卡组中是否存在阶级等于本卡等级的机械族·风属性超量怪兽且能当作超量召唤特殊召唤
function s.spfilter(c,e,tp,lv)
	return c:IsRace(RACE_MACHINE) and c:IsAttribute(ATTRIBUTE_WIND) and c:IsRank(lv) and c:IsAllTypes(TYPE_XYZ+TYPE_MONSTER)
		-- 确认目标怪兽可以被当作超量召唤(SUMMON_TYPE_XYZ)特殊召唤，且存在可用的额外怪兽区/连接区格子
		and c:IsCanBeSpecialSummoned(e,SUMMON_TYPE_XYZ,tp,false,false) and Duel.GetLocationCountFromEx(tp,tp,nil,c)>0
end
-- ②效果(e2)的发动目标检查：确认自身可作为超量素材、满足必须成为超量素材的全局检查，且额外卡组有对应阶级的候选超量怪兽
function s.xyztg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then return c:IsCanOverlay()
		-- 通过 aux.MustMaterialCheck 检查当前玩家是否受到 EFFECT_MUST_BE_XMATERIAL（必须作为超量素材）的效果限制
		and aux.MustMaterialCheck(nil,tp,EFFECT_MUST_BE_XMATERIAL)
		-- 检查自己额外卡组中是否存在阶级等于这张卡当前等级的机械族·风属性超量怪兽
		and Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_EXTRA,0,1,nil,e,tp,c:GetLevel()) end
	-- 设置当前连锁的操作信息：声明将从自己额外卡组特殊召唤1只怪兽(CATEGORY_SPECIAL_SUMMON)
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA)
	-- 向对方玩家(1-tp)提示已选择发动本效果的描述
	Duel.Hint(HINT_OPSELECTED,1-tp,e:GetDescription())
end
-- ②效果(e2)的效果处理：再次校验自身在场且为表侧并满足素材限制，选择额外卡组的超量怪兽当作超量召唤特殊召唤，完成后将自身及所有装备卡叠放为其超量素材。［缺陷(YGO395)：特召前未调用 sc:SetMaterial(nil)（或 sc:SetMaterial(g)）］
function s.xyzop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToChain() or c:IsFacedown() then return end
	-- 结算时再次检查是否满足 EFFECT_MUST_BE_XMATERIAL 限制，不满足则终止处理
	if not aux.MustMaterialCheck(nil,tp,EFFECT_MUST_BE_XMATERIAL) then return end
	-- 向发动玩家(tp)发送提示信息，引导其选择要特殊召唤的怪兽(HINTMSG_SPSUMMON)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让发动玩家(tp)从自己额外卡组选择1只满足条件的机械族·风属性超量怪兽
	local sg=Duel.SelectMatchingCard(tp,s.spfilter,tp,LOCATION_EXTRA,0,1,1,nil,e,tp,c:GetLevel())
	local sc=sg:GetFirst()
	-- 将选中的超量怪兽(sc)当作超量召唤(SUMMON_TYPE_XYZ)特殊召唤到自己场上。［缺陷(YGO395)：缺少 sc:SetMaterial(nil)（或 sc:SetMaterial(g)）！经核实 ocgcore 的 card::xyz_overlay 不会清空或更新 material_cards，若该超量怪兽此前曾被正规超量召唤后回到额外卡组，再次经由本效果特殊召唤时其 GetMaterial() 将残留旧素材，应在特殊召唤前补充 sc:SetMaterial(nil)（或设置对应素材）］
	if sc and Duel.SpecialSummon(sc,SUMMON_TYPE_XYZ,tp,tp,false,false,POS_FACEUP)~=0 then
		sc:CompleteProcedure()
		local g=c:GetEquipGroup()
		g:AddCard(c)
		-- 将自身与自己的装备卡组(g)全部叠放为所特召超量怪兽(sc)的超量素材(Duel.Overlay)
		Duel.Overlay(sc,g)
	end
end
