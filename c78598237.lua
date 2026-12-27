--ヴァルモニカ・イントナーレ
-- 效果：
-- 这个卡名的卡在1回合只能发动1张。
-- ①：从以下效果选1个适用。自己的灵摆区域没有「异响鸣」卡存在的场合，适用的效果由对方来选。
-- ●自己回复500基本分。可以特殊召唤的怪兽在自己墓地存在的场合，再让那之内的1只由对方选出，那只怪兽在自己场上特殊召唤。
-- ●自己受到500伤害。那之后，可以从自己墓地把1只4星怪兽加入手卡。
local s,id,o=GetID()
-- 初始化卡片效果：注册①效果（从回复+特召墓地怪兽或受伤+回收墓地4星怪兽中选1个适用，同名卡1回合1张）。
function s.initial_effect(c)
	-- 这个卡名的卡在1回合只能发动1张。①：从以下效果选1个适用。自己的灵摆区域没有「异响鸣」卡存在的场合，适用的效果由对方来选。●自己回复500基本分。可以特殊召唤的怪兽在自己墓地存在的场合，再让那之内的1只由对方选出，那只怪兽在自己场上特殊召唤。●自己受到500伤害。那之后，可以从自己墓地把1只4星怪兽加入手卡。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_RECOVER+CATEGORY_SPECIAL_SUMMON+CATEGORY_DAMAGE+CATEGORY_TOHAND+CATEGORY_GRAVE_ACTION+CATEGORY_GRAVE_SPSUMMON)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,id+EFFECT_COUNT_CODE_OATH)
	e1:SetOperation(s.activate)
	c:RegisterEffect(e1)
end
-- 特召筛选函数：判断卡片能否被此效果以正常方式特殊召唤到自己场上（无视召唤条件与苏生限制均为false）。
function s.filter(c,e,tp)
	return c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- 回收筛选函数：判断卡片是否为4星怪兽且能够加入手卡。
function s.hfilter(c)
	return c:IsLevel(4) and c:IsAbleToHand()
end
-- ①效果结算函数：未传入op时根据自己灵摆区有无「异响鸣」卡决定由自己还是对方选择分支；分支1回复500LP后由对方从自己墓地选1只可特召怪兽特召到自己场上（注意：该行漏用aux.NecroValleyFilter，王谷生效时会违规特召）；分支2受到500伤害后可从自己墓地选1只4星怪兽加入手卡。
function s.activate(e,tp,eg,ep,ev,re,r,rp,op)
	if op==nil then
		-- 检查自己灵摆区域是否存在「异响鸣」(0x1a3)卡，存在则由自己(tp)选择效果，否则由对方(1-tp)选择。
		local p=Duel.IsExistingMatchingCard(Card.IsSetCard,tp,LOCATION_PZONE,0,1,nil,0x1a3) and tp or 1-tp
		op=aux.SelectFromOptions(p,{true,aux.Stringid(id,1)},{true,aux.Stringid(id,2)})  --"自己回复500基本分/自己受到500伤害"
	end
	if op==1 then
		-- 使自己回复500基本分；若实际回复量小于1（例如被效果转为伤害或未回复），则中断后续特殊召唤处理。
		if Duel.Recover(tp,500,REASON_EFFECT)<1 then return end
		-- 【脚本缺陷/YGO384】让对方从自己墓地非取对象选出1只满足s.filter的怪兽；但e1未设SetTarget/SetOperationInfo(..., LOCATION_GRAVE)且此处漏用aux.NecroValleyFilter(s.filter)（对比第37行分支2已使用），导致「王家长眠之谷」生效时仍会违规选出并特召墓地怪兽。应将s.filter包裹为aux.NecroValleyFilter(s.filter)（或先GetMatchingGroup过滤再Select）。
		local g=Duel.SelectMatchingCard(1-tp,s.filter,tp,LOCATION_GRAVE,0,1,1,nil,e,tp)
		if #g>0 then
			-- 中断效果处理，使回复基本分与接下来的特殊召唤视为不同时处理。
			Duel.BreakEffect()
			-- 将对方选出的怪兽以表侧表示特殊召唤到自己场上。
			Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)
		end
	-- 否则执行分支2：给自己造成500点效果伤害，若实际受到伤害大于0则继续检查墓地回收。
	elseif Duel.Damage(tp,500,REASON_EFFECT)>0 then
		-- 获取自己墓地中受「王家长眠之谷」过滤后仍满足s.hfilter（4星且可加入手卡）的卡片组。
		local g=Duel.GetMatchingGroup(aux.NecroValleyFilter(s.hfilter),tp,LOCATION_GRAVE,0,nil)
		-- 若墓地存在可回收的4星怪兽，询问自己是否将其加入手卡。
		if #g>0 and Duel.SelectYesNo(tp,aux.Stringid(id,3)) then  --"是否从墓地把4星怪兽加入手卡？"
			-- 向自己显示提示信息：请选择要加入手牌的卡。
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
			local sg=g:Select(tp,1,1,nil)
			-- 中断效果处理，使受到伤害与接下来的加入手卡视为不同时处理。
			Duel.BreakEffect()
			-- 将选中的4星怪兽加入持有者手卡。
			Duel.SendtoHand(sg,nil,REASON_EFFECT)
			-- 将加入手卡的卡片展示给对方确认。
			Duel.ConfirmCards(1-tp,sg)
		end
	end
end
