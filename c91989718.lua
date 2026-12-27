--アタック・リフレクター・ユニット
-- 效果：
-- 把自己场上1只「电子龙」作为祭品才能发动。从自己的手卡·卡组特殊召唤1只「电子障壁龙」。
function c91989718.initial_effect(c)
	-- 把自己场上1只「电子龙」作为祭品才能发动。从自己的手卡·卡组特殊召唤1只「电子障壁龙」。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCost(c91989718.cost)
	e1:SetTarget(c91989718.target)
	e1:SetOperation(c91989718.activate)
	c:RegisterEffect(e1)
end
-- 代价函数：检查并选择自己场上1只「电子龙」解放作为发动代价（缺陷：未配合 GetMZoneCount 检查解放 EMZ 怪兽后是否仍能腾出主怪兽区空位）。
function c91989718.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己场上是否存在至少1只卡号为 70095154（「电子龙」）的可解放怪兽。
	if chk==0 then return Duel.CheckReleaseGroup(tp,Card.IsCode,1,nil,70095154) end
	-- 让玩家从自己场上选择1只「电子龙」用于解放。
	local g=Duel.SelectReleaseGroup(tp,Card.IsCode,1,1,nil,70095154)
	-- 以代价原因（REASON_COST）解放选中的「电子龙」。
	Duel.Release(g,REASON_COST)
end
-- 过滤函数：筛选卡号为 68774379（「电子障壁龙」）且可无视召唤条件与苏生限制进行特殊召唤的怪兽。
function c91989718.spfilter(c,e,tp)
	return c:IsCode(68774379) and c:IsCanBeSpecialSummoned(e,0,tp,true,true)
end
-- 目标函数：检查怪兽区空位与手卡·卡组中是否存在「电子障壁龙」，并登记特殊召唤操作信息。
function c91989718.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 【脚本缺陷/YGO355】使用 Duel.GetLocationCount(tp,LOCATION_MZONE)>-1 检查空位是错误的：当自己主怪兽区5格已满且额外怪兽区（EMZ）存在「电子龙」时，GetLocationCount 返回 0 仍满足 >-1，导致允许发动并解放 EMZ 怪兽，但处理时主怪兽区仍满而无法特召（满场空发）。应改用 Duel.GetMZoneCount(tp,c)>0（在 cost 筛选器中校验解放该怪兽后是否有可用主怪兽区格，并在 target 中配合 e:GetLabel() 判断）。
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>-1
		-- 并且检查自己手卡·卡组中是否存在至少1只满足 spfilter 条件的「电子障壁龙」。
		and Duel.IsExistingMatchingCard(c91989718.spfilter,tp,LOCATION_HAND+LOCATION_DECK,0,1,nil,e,tp) end
	-- 设置操作信息：预计从自己手卡·卡组特殊召唤1只怪兽（CATEGORY_SPECIAL_SUMMON）。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_HAND+LOCATION_DECK)
end
-- 效果处理函数：若自己怪兽区有空位，则从手卡·卡组选择1只「电子障壁龙」表侧表示特殊召唤并标记完成正规召唤手续。
function c91989718.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 检查自己怪兽区当前是否仍有可用空位；若无空位则终止处理。
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	-- 向自己发送选择提示：请选择要特殊召唤的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让玩家从自己手卡·卡组选择1只满足 spfilter 条件的「电子障壁龙」。
	local g=Duel.SelectMatchingCard(tp,c91989718.spfilter,tp,LOCATION_HAND+LOCATION_DECK,0,1,1,nil,e,tp)
	if g:GetCount()~=0 then
		-- 以特殊召唤方式无视召唤条件与苏生限制将选中的「电子障壁龙」表侧表示特殊召唤到自己场上。
		Duel.SpecialSummon(g,0,tp,tp,true,true,POS_FACEUP)
		g:GetFirst():CompleteProcedure()
	end
end
