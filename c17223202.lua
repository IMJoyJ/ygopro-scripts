--アマゾネスの鎖使い－死に際の鎖舞い－
local s,id,o=GetID()
if not CATEGORY_DECK_SPSUMMON then
	CATEGORY_DECK_SPSUMMON=0x800000000
end
-- 注册这张卡被送去墓地时支付基本分发动的①效果
function s.initial_effect(c)
	-- 这个卡名的效果1回合只能使用1次。①：自己墓地有其他的「亚马逊」怪兽存在，这张卡被送去墓地的场合，支付1000基本分才能发动。对方可以从自身的卡组·额外卡组把1只10星怪兽给自己确认，不确认的场合对方手卡随机选1张丢弃；确认的场合，自己可以把那只怪兽无视召唤条件在自己场上特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_DECK_SPSUMMON+CATEGORY_HANDES_OPPO+CATEGORY_DECKDES)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetProperty(EFFECT_FLAG_DELAY)
	e1:SetCode(EVENT_TO_GRAVE)
	e1:SetCountLimit(1,id)
	e1:SetCost(s.cost)
	e1:SetTarget(s.sptg)
	e1:SetOperation(s.spop)
	c:RegisterEffect(e1)
end
-- ①效果的Cost函数：检查并支付1000基本分
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查控制者是否有足够的基本分以支付1000点代价
	if chk==0 then return Duel.CheckLPCost(tp,1000) end
	-- 让控制者支付1000点基本分
	Duel.PayLPCost(tp,1000)
end
-- 过滤属于「亚马逊」字段的怪兽卡
function s.cfilter(c)
	return c:IsSetCard(0x4) and c:IsType(TYPE_MONSTER)
end
-- ①效果的Target函数：检查对方卡组·额外·手卡有卡且自己墓地有其他「亚马逊」怪兽
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查对方卡组、额外卡组或手卡中是否存在至少1张卡
	if chk==0 then return Duel.IsExistingMatchingCard(aux.TRUE,tp,0,LOCATION_DECK+LOCATION_EXTRA+LOCATION_HAND,1,nil)
		-- 检查自己墓地是否存在本卡以外的「亚马逊」怪兽
		and Duel.IsExistingMatchingCard(s.cfilter,tp,LOCATION_GRAVE,0,1,e:GetHandler()) end
end
-- 过滤等级为10的怪兽卡
function s.spfilter(c)
	return c:IsLevel(10) and c:IsType(TYPE_MONSTER)
end
-- ①效果的Operation函数：让对方选择是否从卡组·额外卡组展示1只10星怪兽供己方无视条件特召，否则随机丢弃对方1张手卡
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 检查对方卡组或额外卡组中是否存在10星怪兽
	if Duel.IsExistingMatchingCard(s.spfilter,tp,0,LOCATION_DECK+LOCATION_EXTRA,1,nil,e,tp)
		-- 询问对方是否选择从卡组·额外卡组挑选1只10星怪兽给己方确认
		and Duel.SelectYesNo(1-tp,aux.Stringid(id,1)) then
		-- 向对方发送“请选择要操作的卡”的提示信息
		Duel.Hint(HINT_SELECTMSG,1-tp,HINTMSG_OPERATECARD)  --"请选择要操作的卡"
		-- 让对方从其卡组或额外卡组选择1只10星怪兽
		local g=Duel.SelectMatchingCard(1-tp,s.spfilter,1-tp,LOCATION_DECK+LOCATION_EXTRA,0,1,1,nil,e,tp)
		if g:GetCount()>0 then
			local tc=g:GetFirst()
			if tc then
				-- 将对方选择的怪兽展示给己方确认
				Duel.ConfirmCards(tp,tc)
				local flag=tc:IsCanBeSpecialSummoned(e,0,tp,true,false,POS_FACEUP,tp)
					-- 若该怪兽在卡组，检查自己主怪兽区是否有可用空位
					and (tc:IsLocation(LOCATION_DECK) and Duel.GetMZoneCount(tp)>0
						-- 若该怪兽在额外卡组，检查自己场上是否有可用于额外卡组特殊召唤的空位
						or tc:IsLocation(LOCATION_EXTRA) and Duel.GetLocationCountFromEx(tp,tp,nil,tc)>0)
				-- 若可特殊召唤，询问己方是否将其特殊召唤到自己场上
				if flag and Duel.SelectYesNo(tp,aux.Stringid(id,2)) then
					-- 以无视召唤条件的方式将目标怪兽表侧表示特殊召唤到自己场上的第一步
					if Duel.SpecialSummonStep(tc,0,tp,tp,true,false,POS_FACEUP) then
						-- 这个效果特殊召唤的怪兽直到回合结束时不能把效果发动。
						local e1=Effect.CreateEffect(e:GetHandler())
						e1:SetType(EFFECT_TYPE_SINGLE)
						e1:SetCode(EFFECT_CANNOT_TRIGGER)
						e1:SetProperty(EFFECT_FLAG_IGNORE_IMMUNE+EFFECT_FLAG_CANNOT_DISABLE)
						e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
						tc:RegisterEffect(e1)
						-- 完成特殊召唤流程并触发相关时点
						Duel.SpecialSummonComplete()
					end
				elseif tc:IsLocation(LOCATION_DECK) then
					-- 若未特殊召唤且该怪兽来自对方卡组，则洗切对方卡组
					Duel.ShuffleDeck(1-tp)
				end
			end
		end
	else
		-- 获取对方手卡中可因效果丢弃的卡片组
		local g=Duel.GetMatchingGroup(Card.IsDiscardable,tp,0,LOCATION_HAND,nil,REASON_EFFECT)
		if g:GetCount()>0 then
			local sg=g:RandomSelect(1-tp,1)
			-- 将随机选出的1张对方手卡作为丢弃送去墓地
			Duel.SendtoGrave(sg,REASON_DISCARD+REASON_EFFECT)
		end
	end
end
