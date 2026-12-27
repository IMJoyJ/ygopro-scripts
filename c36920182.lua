--世壊同心
-- 效果：
-- 这个卡名的卡在1回合只能发动1张。
-- ①：可以从以下效果选择1个发动。
-- ●从自己墓地把1只攻击力1500/守备力2100的怪兽特殊召唤。
-- ●自己的场上（表侧表示）·墓地·除外状态的1只「维萨斯-斯塔弗罗斯特」和4只攻击力1500/守备力2100的怪兽回到卡组，把1只「维萨斯」同调怪兽当作同调召唤从额外卡组特殊召唤。
local s,id,o=GetID()
-- 卡片初始化函数：注册卡名记述与①发动效果。
function s.initial_effect(c)
	-- 记录本卡卡文记载了「维萨斯-斯塔弗罗斯特」（56099748）的卡名。
	aux.AddCodeList(c,56099748)
	-- 这个卡名的卡在1回合只能发动1张。①：可以从以下效果选择1个发动。●从自己墓地把1只攻击力1500/守备力2100的怪兽特殊召唤。●自己的场上（表侧表示）·墓地·除外状态的1只「维萨斯-斯塔弗罗斯特」和4只攻击力1500/守备力2100的怪兽回到卡组，把1只「维萨斯」同调怪兽当作同调召唤从额外卡组特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,id+EFFECT_COUNT_CODE_OATH)
	e1:SetTarget(s.target)
	e1:SetOperation(s.activate)
	c:RegisterEffect(e1)
end
-- 苏生筛选条件：攻击力1500、守备力2100的怪兽，且可以被本效果特殊召唤。
function s.spfilter(c,e,tp)
	return c:IsAttack(1500) and c:IsDefense(2100) and c:IsType(TYPE_MONSTER)
		and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- 回卡组筛选条件1：卡号为56099748（「维萨斯-斯塔弗罗斯特」）的卡。
function s.tdfilter1(c)
	return c:IsCode(56099748)
end
-- 回卡组筛选条件2：攻击力1500且守备力2100的卡（因在场上/墓地/除外检查，此处判定当前攻守数值）。
function s.tdfilter2(c)
	return c:IsAttack(1500) and c:IsDefense(2100)
end
-- 5张回卡组组合校验：确认将g移出后仍有可从额外卡组当作同调召唤特召的「维萨斯」同调怪兽，且g可拆分为1张「维萨斯-斯塔弗罗斯特」与4张攻击力1500/守备力2100的怪兽。
function s.tdcheck(g,e,tp)
	-- 检查把卡片组g视为离场后，额外卡组是否仍存在可被当作同调召唤特殊召唤到场上的「维萨斯」同调怪兽。
	if not Duel.IsExistingMatchingCard(s.synfilter,tp,LOCATION_EXTRA,0,1,nil,e,tp,g) then return false end
	local g1=g:Filter(s.tdfilter1,nil)
	if #g1==1 and g:FilterCount(s.tdfilter2,g1)==4 then return true end
	return g:CheckSubGroupEach({s.tdfilter1,s.tdfilter2,s.tdfilter2,s.tdfilter2,s.tdfilter2})
end
-- CheckSubGroup的提前剪枝函数：确保选中的卡片组长度大于1时已包含至少1张「维萨斯-斯塔弗罗斯特」，加速枚举。
function s.gcheck(g)
	return #g==1 or g:IsExists(s.tdfilter1,1,nil)
end
-- 额外卡组怪兽筛选条件：「维萨斯」（0x198）字段、可被本效果当作同调召唤特殊召唤，且（当提供g时）在g离场后额外卡组特召位置充足。
function s.synfilter(c,e,tp,g)
	return c:IsSetCard(0x198) and c:IsCanBeSpecialSummoned(e,SUMMON_TYPE_SYNCHRO,tp,false,false)
		-- 检查在指定卡片组g离开怪兽区后，自己场上是否仍有可供该额外卡组怪兽特殊召唤的格子。
		and (g==nil or Duel.GetLocationCountFromEx(tp,tp,g,c)>0)
end
-- 回卡组候选卡筛选条件：满足条件1或条件2、为表侧表示（或在墓地）且可以返回卡组。
function s.tdfilter(c)
	return (s.tdfilter1(c) or s.tdfilter2(c)) and c:IsFaceupEx() and c:IsAbleToDeck()
end
-- e1的目标函数：分别判定两个分支是否可行，让玩家选择要发动的分支并记录到Label，同时按分支动态设置Category与OperationInfo。
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 判定分支1条件之一：自己怪兽区域至少有1个可用空格。
	local b1=Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 判定分支1条件之二：自己墓地至少存在1只满足s.spfilter的怪兽。
		and Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_GRAVE,0,1,nil,e,tp)
	if chk==0 and b1 then return true end
	-- 获取自己场上（表侧表示）、墓地及除外区中所有满足s.tdfilter的候选卡。
	local g=Duel.GetMatchingGroup(s.tdfilter,tp,LOCATION_MZONE+LOCATION_GRAVE+LOCATION_REMOVED,0,nil)
	-- 为后续CheckSubGroup设置提前剪枝回调s.gcheck。
	aux.GCheckAdditional=s.gcheck
	-- 判定分支2条件之一：检查自己场上没有受到“必须作为同调素材”限制的怪兽。
	local b2=aux.MustMaterialCheck(nil,tp,EFFECT_MUST_BE_SMATERIAL)
		-- 判定分支2条件之二：额外卡组至少存在1只满足s.synfilter的「维萨斯」同调怪兽。
		and Duel.IsExistingMatchingCard(s.synfilter,tp,LOCATION_EXTRA,0,1,nil,e,tp,nil)
		and g:CheckSubGroup(s.tdcheck,5,5,e,tp)
	-- 清除aux.GCheckAdditional，避免影响其他脚本的SubGroup检查。
	aux.GCheckAdditional=nil
	if chk==0 then return b1 or b2 end
	local op=0
	if b1 and b2 then
		-- 两个分支均可发动时，让玩家在“从墓地特殊召唤”和“回收并同调召唤”之间选择1个。
		op=Duel.SelectOption(tp,aux.Stringid(id,0),aux.Stringid(id,1))  --"从墓地特殊召唤/回收并同调召唤"
	elseif b1 then
		-- 仅分支1可发动时，向玩家确认并选择“从墓地特殊召唤”（返回0）。
		op=Duel.SelectOption(tp,aux.Stringid(id,0))  --"从墓地特殊召唤"
	else
		-- 仅分支2可发动时，向玩家确认并选择“回收并同调召唤”（返回结果+1得到1）。
		op=Duel.SelectOption(tp,aux.Stringid(id,1))+1  --"回收并同调召唤"
	end
	e:SetLabel(op)
	if op==0 then
		e:SetCategory(CATEGORY_SPECIAL_SUMMON)
		-- 登记分支1的操作信息：预计从自己墓地特殊召唤1只怪兽。
		Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_GRAVE)
	else
		e:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_TODECK)
		-- 登记分支2的操作信息之一：预计从额外卡组特殊召唤1只怪兽。
		Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA)
		-- 登记分支2的操作信息之二：预计从自己场上、墓地或除外区让5张卡返回卡组。
		Duel.SetOperationInfo(0,CATEGORY_TODECK,nil,5,tp,LOCATION_MZONE+LOCATION_GRAVE+LOCATION_REMOVED)
	end
end
-- e1的处理函数：按所选分支执行墓地苏生，或将5张卡洗回卡组后把1只「维萨斯」同调怪兽当作同调召唤从额外卡组特殊召唤。
function s.activate(e,tp,eg,ep,ev,re,r,rp)
	if e:GetLabel()==0 then
		-- 向发动玩家发送选择提示：“请选择要特殊召唤的卡”。
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
		-- 从自己墓地（应用王家长眠之谷过滤）选择1只满足s.spfilter的怪兽。
		local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.spfilter),tp,LOCATION_GRAVE,0,1,1,nil,e,tp)
		if g:GetCount()>0 then
			-- 将选中的怪兽以表侧表示特殊召唤到自己场上。
			Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)
		end
	else
		-- 处理时再次检查自己场上是否受“必须作为同调素材”效果限制，若受限则中止处理。
		if not aux.MustMaterialCheck(nil,tp,EFFECT_MUST_BE_SMATERIAL) then return end
		-- 获取自己场上、墓地及除外区中所有满足s.tdfilter且不受王家长眠之谷影响的候选卡。
		local g=Duel.GetMatchingGroup(aux.NecroValleyFilter(s.tdfilter),tp,LOCATION_MZONE+LOCATION_GRAVE+LOCATION_REMOVED,0,nil)
		-- 向发动玩家发送选择提示：“请选择要返回卡组的卡”。
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)  --"请选择要返回卡组的卡"
		local sg=g:SelectSubGroup(tp,s.tdcheck,false,5,5,e,tp)
		if sg then
			-- 为选中的5张要返回卡组的卡显示对象确认提示。
			Duel.HintSelection(sg)
			-- 将选中的5张卡洗回持有者卡组；若至少成功返回1张，则继续执行后续特殊召唤。
			if Duel.SendtoDeck(sg,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)~=0 then
				-- 向发动玩家发送选择提示：“请选择要特殊召唤的卡”。
				Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
				-- 从额外卡组选择1只满足s.synfilter的「维萨斯」同调怪兽。
				local tg=Duel.SelectMatchingCard(tp,s.synfilter,tp,LOCATION_EXTRA,0,1,1,nil,e,tp,nil)
				local tc=tg:GetFirst()
				if tc then
					-- 【真实缺陷/YGO395】直接以 SUMMON_TYPE_SYNCHRO 当作同调召唤特殊召唤，但未在召唤前调用 tc:SetMaterial(nil)。经核查 ocgcore（operations.cpp:2787），仅正规召唤手续会清空 material_cards，Duel.SpecialSummon 不会自动清空；若目标怪兽曾被正规同调召唤后返回额外卡组，其 tc:GetMaterial() 会残留旧素材引用。建议在 SpecialSummon 前补充 tc:SetMaterial(nil)。
					Duel.SpecialSummon(tc,SUMMON_TYPE_SYNCHRO,tp,tp,false,false,POS_FACEUP)
					tc:CompleteProcedure()
				end
			end
		end
	end
end
