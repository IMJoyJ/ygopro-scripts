--ЯRUM－レイド・ラプターズ・フォース
-- 效果：
-- 这个卡名的卡在1回合只能发动1张。
-- ①：自己·对方的主要阶段以及对方战斗阶段，以包含场上的怪兽的自己的场上·墓地的「急袭猛禽」超量怪兽2只以上为对象才能发动。把持有和那2只以上的怪兽的阶级合计相同阶级的1只「急袭猛禽」超量怪兽当作超量召唤从额外卡组特殊召唤，把作为对象的怪兽作为那超量素材（作为对象的怪兽持有超量素材的场合，那些也全部作为超量素材）。
local s,id,o=GetID()
-- 初始化卡片效果：注册「起翼升阶魔法-急袭猛禽之力」的发动效果e1，设置取对象、誓约同名1回合1次限制及对应的条件/目标/处理函数。
function s.initial_effect(c)
	-- 这个卡名的卡在1回合只能发动1张。①：自己·对方的主要阶段以及对方战斗阶段，以包含场上的怪兽的自己的场上·墓地的「急袭猛禽」超量怪兽2只以上为对象才能发动。把持有和那2只以上的怪兽的阶级合计相同阶级的1只「急袭猛禽」超量怪兽当作超量召唤从额外卡组特殊召唤，把作为对象的怪兽作为那超量素材（作为对象的怪兽持有超量素材的场合，那些也全部作为超量素材）。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,id+EFFECT_COUNT_CODE_OATH)
	e1:SetCondition(s.condition)
	e1:SetTarget(s.target)
	e1:SetOperation(s.activate)
	c:RegisterEffect(e1)
end
-- 发动条件函数：限制只能在自己·对方的主要阶段1/2以及对方的战斗阶段（含战斗开始到战斗结束）发动。
function s.condition(e,tp,eg,ep,ev,re,r,rp)
	-- 检查当前为主要阶段1、主要阶段2，或当前不是tp的回合且处于战斗阶段范围内（PHASE_BATTLE_START至PHASE_BATTLE）。
	return Duel.GetCurrentPhase()==PHASE_MAIN1 or Duel.GetCurrentPhase()==PHASE_MAIN2 or Duel.GetTurnPlayer()~=tp and Duel.GetCurrentPhase()>=PHASE_BATTLE_START and Duel.GetCurrentPhase()<=PHASE_BATTLE
end
-- 对象过滤函数filter1：判断卡片是否为阶级大于0、表侧表示、卡名带有「急袭猛禽」（0xba）、可成为效果e的对象且未被禁止的超量怪兽。
function s.filter1(c,e)
	return c:GetRank()>0 and c:IsFaceup() and c:IsSetCard(0xba) and c:IsCanBeEffectTarget(e) and not c:IsForbidden()
end
-- 特招过滤函数filter2：计算对象组mg的阶级总和rk，判断额外卡组怪兽是否为阶级等于rk、带有「急袭猛禽」（0xba）、可当作超量召唤特殊召唤且有合法额外卡组出场空格。
function s.filter2(c,e,tp,mg)
	local rk=mg:GetSum(Card.GetRank)
	-- 判断候选怪兽c的阶级是否等于mg阶级总和rk、是否为「急袭猛禽」、能否以超量召唤方式特招且额外卡组出场格子大于0。
	return c:IsRank(rk) and c:IsSetCard(0xba) and c:IsCanBeSpecialSummoned(e,SUMMON_TYPE_XYZ,tp,false,false) and Duel.GetLocationCountFromEx(tp,tp,nil,c)>0
end
-- 子组选择校验函数fselect：要求所选对象组g至少包含1只场上怪兽，且额外卡组存在满足filter2的对应阶级怪兽。
function s.fselect(g,tp,e)
	-- 检查所选对象组g中是否存在至少1只位于自己怪兽区（LOCATION_MZONE）的卡，且额外卡组有匹配阶级合计的「急袭猛禽」超量怪兽。
	return g:IsExists(Card.IsLocation,1,nil,LOCATION_MZONE) and Duel.IsExistingMatchingCard(s.filter2,tp,LOCATION_EXTRA,0,1,nil,e,tp,g)
end
-- 效果目标函数：拒绝对象转移（if chkc then return false），收集场上与墓地满足filter1的怪兽并选出2只以上合法对象，登记特招及离墓操作信息。
function s.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return false end
	-- 获取tp自己怪兽区和墓地中所有满足filter1条件的「急袭猛禽」超量怪兽。
	local rg=Duel.GetMatchingGroup(s.filter1,tp,LOCATION_MZONE+LOCATION_GRAVE,0,nil,e)
	if chk==0 then return rg:CheckSubGroup(s.fselect,2,99,tp,e) end
	-- 向tp发送选卡提示信息：请选择效果的对象。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)  --"请选择效果的对象"
	local sg=rg:SelectSubGroup(tp,s.fselect,false,2,99,tp,e)
	-- 将选中的2只以上怪兽sg设置为当前连锁的对象。
	Duel.SetTargetCard(sg)
	-- 登记当前连锁的操作信息：从tp额外卡组特殊召唤1只怪兽（CATEGORY_SPECIAL_SUMMON）。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA)
	-- 登记当前连锁的操作信息：将对象组sg中位于墓地的卡标记为涉及离开墓地（CATEGORY_LEAVE_GRAVE）。
	Duel.SetOperationInfo(0,CATEGORY_LEAVE_GRAVE,sg:Filter(Card.IsLocation,nil,LOCATION_GRAVE),1,0,0)
end
-- 叠放素材过滤函数ovfilter：判断卡片是否可成为超量素材（IsCanOverlay）且不受当前效果e影响。
function s.ovfilter(c,e)
	return c:IsCanOverlay() and not c:IsImmuneToEffect(e)
end
-- 效果处理函数：获取仍与连锁关联的对象（至少2只），选择匹配阶级合计的「急袭猛禽」超量怪兽当作超量召唤特招，完成正规召唤手续后将对象怪兽及其原超量素材全部叠放至该怪兽下方。
function s.activate(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取当前连锁中仍然有效关联的所有对象卡片组tg。
	local tg=Duel.GetTargetsRelateToChain()
	if tg:GetCount()<2 then return end
	-- 向tp发送选卡提示信息：请选择要特殊召唤的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让tp从额外卡组选择1只满足filter2（阶级等于tg阶级合计）的「急袭猛禽」超量怪兽。
	local sg=Duel.SelectMatchingCard(tp,s.filter2,tp,LOCATION_EXTRA,0,1,1,nil,e,tp,tg)
	local sc=sg:GetFirst()
	-- 【脚本缺陷/YGO395】将选中的额外卡组怪兽sc以超量召唤方式（SUMMON_TYPE_XYZ）表侧攻击表示特殊召唤。缺陷：此处当作正规超量召唤特招，但前后缺少sc:SetMaterial(nil)（或sc:SetMaterial(og)）；根据ocgcore源码card::set_material机制，Duel.Overlay不会清空或更新card::material_cards，若目标怪兽sc曾被正规召唤过并回到额外卡组，再次以此效果特招后其GetMaterial()将残留旧素材信息（参见#1863）。正确写法应在特招前或Overlay前补充sc:SetMaterial(nil)（或按实际素材设置）。
	if sc and Duel.SpecialSummon(sc,SUMMON_TYPE_XYZ,tp,tp,false,false,POS_FACEUP)~=0 then
		sc:CompleteProcedure()
		local og=tg:Filter(s.ovfilter,nil,e)
		-- 遍历过滤后可叠放且不受效果e免疫的对象怪兽组og。
		for tc in aux.Next(og) do
			local mg=tc:GetOverlayGroup()
			if mg:GetCount()~=0 then
				-- 若当前对象怪兽tc本身持有超量素材mg，则先将这些超量素材全部叠放到sc下方作为超量素材。
				Duel.Overlay(sc,mg)
			end
			-- 将对象怪兽tc自身叠放到sc下方作为超量素材。
			Duel.Overlay(sc,Group.FromCards(tc))
		end
	end
end
