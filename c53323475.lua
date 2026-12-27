--傀儡流儀－パペット・シャーク
-- 效果：
-- 这个卡名的卡在1回合只能发动1张。
-- ①：场上1个超量素材取除，从自己卡组上面把4张卡翻开，从那之中选1张。那张卡种类的以下效果适用。剩下的卡用原本的顺序回到卡组上面。
-- ●怪兽·魔法：选的卡加入手卡。
-- ●陷阱：选的卡在自己场上盖放。这个效果盖放的卡在盖放的回合也能发动。
local s,id,o=GetID()
-- 初始化卡片效果：注册这张卡的发动效果e1，并限定这个卡名的卡在1回合只能发动1张
function s.initial_effect(c)
	-- 这个卡名的卡在1回合只能发动1张。①：场上1个超量素材取除，从自己卡组上面把4张卡翻开，从那之中选1张。那张卡种类的以下效果适用。剩下的卡用原本的顺序回到卡组上面。●怪兽·魔法：选的卡加入手卡。●陷阱：选的卡在自己场上盖放。这个效果盖放的卡在盖放的回合也能发动。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH+CATEGORY_SSET)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,id+EFFECT_COUNT_CODE_OATH)
	e1:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_END_PHASE)
	e1:SetTarget(s.thtg)
	e1:SetOperation(s.thop)
	c:RegisterEffect(e1)
end
-- 发动条件检查：确认场上存在可取除的1个超量素材且自己卡组数量不少于4张
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 在检查阶段要求双方场上至少有1个可取除的超量素材，且自己卡组至少有4张卡
	if chk==0 then return Duel.CheckRemoveOverlayCard(tp,1,1,1,REASON_EFFECT) and Duel.GetFieldGroupCount(tp,LOCATION_DECK,0)>=4 end
end
-- 过滤翻开的卡中可被选中的目标：陷阱卡需魔陷区有空位，怪兽·魔法卡需可加入手卡（真缺陷[YGO382]：陷阱分支未检查IsSSetable()或not c:IsForbidden()）
function s.thfilter(c,tp)
	-- 判断陷阱卡是否可选中（真缺陷[YGO382]：仅检查了魔陷区空位，未调用c:IsSSetable()或not c:IsForbidden()，若翻开的陷阱被禁止令宣言或受不能盖放效果影响仍会被选中并传给Duel.SSet）
	return c:IsType(TYPE_TRAP) and Duel.GetLocationCount(tp,LOCATION_SZONE)>0
		or c:IsType(TYPE_MONSTER+TYPE_SPELL) and c:IsAbleToHand()
end
-- 效果处理函数：取除场上1个超量素材，翻开自己卡组上面4张卡，选1张并按种类盖放（可当回合发动）或加入手卡，其余按原顺序留在卡组顶
function s.thop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 从自己或对方场上取除1个超量素材并确认是否取除成功
	if Duel.RemoveOverlayCard(tp,1,1,1,1,REASON_EFFECT)~=0 then
		-- 翻开并向双方确认自己卡组最上方的4张卡
		Duel.ConfirmDecktop(tp,4)
		-- 从卡组顶的4张卡中筛选出满足thfilter条件的可操作卡片组
		local g=Duel.GetDecktopGroup(tp,4):Filter(s.thfilter,nil,tp)
		if #g>0 then
			-- 禁止下一次操作触发卡组洗切检测，使剩下的卡以原本顺序留在卡组最上方
			Duel.DisableShuffleCheck()
			-- 提示玩家选择要操作的卡
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_OPERATECARD)  --"请选择要操作的卡"
			-- 开启翻开卡组顶选卡的顺序展示，避免打乱卡组顶顺序
			Duel.RevealSelectDeckSequence(true)
			local sc=g:Select(tp,1,1,nil):GetFirst()
			-- 结束翻开卡组顶选卡的顺序展示
			Duel.RevealSelectDeckSequence(false)
			if sc:IsType(TYPE_TRAP) then
				-- 将选中的陷阱卡盖放到自己的魔法与陷阱区域（真缺陷[YGO382]：脚本全程未校验IsSSetable()或not c:IsForbidden()；经查ocgcore operations.cpp中field::sset_g不检查STATUS_FORBIDDEN，被禁止令宣言的陷阱卡会被非法盖放上场，应在thfilter中改为c:IsSSetable()）
				if Duel.SSet(tp,sc)>0 then
					-- 这个效果盖放的卡在盖放的回合也能发动。
					local e1=Effect.CreateEffect(c)
					e1:SetDescription(aux.Stringid(id,1))  --"适用「傀儡流仪-傀儡鲨」的效果来发动"
					e1:SetType(EFFECT_TYPE_SINGLE)
					e1:SetCode(EFFECT_TRAP_ACT_IN_SET_TURN)
					e1:SetProperty(EFFECT_FLAG_SET_AVAILABLE)
					e1:SetReset(RESET_EVENT+RESETS_STANDARD)
					sc:RegisterEffect(e1)
				end
			else
				-- 将选中的怪兽卡或魔法卡加入自己的手卡
				Duel.SendtoHand(sc,nil,REASON_EFFECT)
				-- 将加入手卡的卡展示给对方确认
				Duel.ConfirmCards(1-tp,sc)
				-- 洗切自己的手卡
				Duel.ShuffleHand(tp)
			end
		end
	end
end
