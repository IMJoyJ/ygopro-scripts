--閻魔の裁き
-- 效果：
-- ①：对方对怪兽的特殊召唤成功时才能发动。那些怪兽破坏。那之后，以下效果可以适用。
-- ●从自己墓地把5只不死族怪兽除外，从手卡·卡组把1只7星以上的不死族怪兽特殊召唤。
function c32120116.initial_effect(c)
	-- ①：对方对怪兽的特殊召唤成功时才能发动。那些怪兽破坏。那之后，以下效果可以适用。●从自己墓地把5只不死族怪兽除外，从手卡·卡组把1只7星以上的不死族怪兽特殊召唤。【脚本缺陷提示】e1未声明CATEGORY_DECKDES且target未标注LOCATION_DECK，会导致《灰流丽》无法连锁本卡（同时缺少CATEGORY_GRAVE_ACTION也影响《屋敷童》对墓地除外处理的连锁判定）。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_DESTROY+CATEGORY_REMOVE+CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_SPSUMMON_SUCCESS)
	e1:SetTarget(c32120116.target)
	e1:SetOperation(c32120116.activate)
	c:RegisterEffect(e1)
end
-- 定义过滤函数filter：判断怪兽是否为指定玩家（tp，调用时传1-tp）所召唤·特殊召唤的怪兽。
function c32120116.filter(c,tp)
	return c:IsSummonPlayer(tp)
end
-- ①效果的发动检查与操作信息设置函数target：确认本次特殊召唤成功的怪兽中有对方特召的怪兽，将其设为广义对象并设置破坏操作信息。
function c32120116.target(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return eg:IsExists(c32120116.filter,1,nil,1-tp) end
	-- 将本次事件中特殊召唤成功的全部怪兽组eg设为广义连锁对象（用于处理时通过IsRelateToEffect判定是否仍在场）。
	Duel.SetTargetCard(eg)
	local g=eg:Filter(c32120116.filter,nil,1-tp)
	-- 设置当前连锁的操作信息：类型为破坏（CATEGORY_DESTROY），预计对象为对方特召的怪兽组g。【脚本缺陷】此处未补充标注LOCATION_DECK的CATEGORY_SPECIAL_SUMMON信息（且e1未声明CATEGORY_DECKDES），导致《灰流丽》无法连锁。
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,1,0,0)
end
-- 定义过滤函数filter2：筛选由对方特殊召唤且仍与本效果保持联系的怪兽。
function c32120116.filter2(c,e,tp)
	return c:IsSummonPlayer(tp) and c:IsRelateToEffect(e)
end
-- 定义除外过滤函数rmfilter：筛选自己墓地中可被除外的不死族（RACE_ZOMBIE）怪兽。
function c32120116.rmfilter(c)
	return c:IsRace(RACE_ZOMBIE) and c:IsAbleToRemove()
end
-- 定义特殊召唤过滤函数spfilter：筛选手卡·卡组中7星以上且可被以此效果特殊召唤的不死族怪兽。
function c32120116.spfilter(c,e,tp)
	return c:IsRace(RACE_ZOMBIE) and c:IsLevelAbove(7) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- ①效果的处理函数activate：先破坏对方特殊召唤的怪兽；若成功破坏，则可选从墓地除外5只不死族怪兽并从手卡·卡组特殊召唤1只7星以上的不死族怪兽。
function c32120116.activate(e,tp,eg,ep,ev,re,r,rp)
	local g=eg:Filter(c32120116.filter2,nil,e,1-tp)
	-- 确认存在满足条件的对方特召怪兽且至少成功破坏了1只，之后才允许进入可选的“●”效果处理。
	if #g>0 and Duel.Destroy(g,REASON_EFFECT)>0 then
		-- 获取自己墓地中不受「王家长眠之谷」限制（aux.NecroValleyFilter）且可除外的不死族怪兽组g1。
		local g1=Duel.GetMatchingGroup(aux.NecroValleyFilter(c32120116.rmfilter),tp,LOCATION_GRAVE,0,nil)
		-- 获取自己手卡和卡组中满足7星以上不死族且可特殊召唤条件的怪兽组g2。
		local g2=Duel.GetMatchingGroup(c32120116.spfilter,tp,LOCATION_HAND+LOCATION_DECK,0,nil,e,tp)
		-- 检查墓地可除外不死族至少5只、手卡·卡组有可特召怪兽，并询问玩家是否适用后续“●”效果。
		if #g1>4 and #g2>0 and Duel.SelectYesNo(tp,aux.Stringid(32120116,0)) then  --"是否特殊召唤？"
			-- 向自己（tp）发送提示信息，准备选择要从墓地除外的5只不死族怪兽。
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)  --"请选择要除外的卡"
			local rg=g1:Select(tp,5,5,nil)
			-- 将选出的5只墓地不死族怪兽以表侧表示除外，并确认成功除外满5只后才执行特召。
			if Duel.Remove(rg,POS_FACEUP,REASON_EFFECT)==5 then
				-- 向自己（tp）发送提示信息，准备选择要从手卡·卡组特殊召唤的不死族怪兽。
				Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
				local sg=g2:Select(tp,1,1,nil)
				if #sg>0 then
					-- 【真缺陷 / YGO266】将选中的7星以上不死族怪兽sg表侧表示特殊召唤到自己场上（来源可为手卡或卡组）。错误原因：e1:SetCategory仅设置了CATEGORY_DESTROY+CATEGORY_REMOVE+CATEGORY_SPECIAL_SUMMON，未声明CATEGORY_DECKDES，且target中的SetOperationInfo未标注LOCATION_DECK。实际影响：按《灰流丽》(c14558127)脚本逻辑，引擎无法识别本卡包含从卡组特殊召唤的效果，导致《灰流丽》完全无法连锁《阎魔的裁决》。正确思路：在e1:SetCategory中补充CATEGORY_DECKDES（或在target中补充LOCATION_DECK的CATEGORY_SPECIAL_SUMMON操作信息）；另注，本卡同样未声明CATEGORY_GRAVE_ACTION，会连带影响《屋敷童》对墓地除外处理的连锁判定。
					Duel.SpecialSummon(sg,0,tp,tp,false,false,POS_FACEUP)
				end
			end
		end
	end
end
