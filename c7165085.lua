--おとり人形
-- 效果：
-- 选择魔法与陷阱卡区域盖放的1张卡发动。选择的卡翻开确认，那张卡是陷阱卡的场合，强制发动。发动时机不正确的场合，那个效果无效并破坏。那张卡是陷阱卡以外的场合，回到原状。这张卡发动后，不送去墓地回到卡组。
function c7165085.initial_effect(c)
	-- 「选择魔法与陷阱卡区域盖放的1张卡发动。选择的卡翻开确认，那张卡是陷阱卡的场合，强制发动。发动时机不正确的场合，那个效果无效并破坏。那张卡是陷阱卡以外的场合，回到原状。」并处理「这张卡发动后，不送去墓地回到卡组。」
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_DESTROY)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetTarget(c7165085.target)
	e1:SetOperation(c7165085.activate)
	c:RegisterEffect(e1)
end
-- 定义过滤函数，筛选里侧表示且不在场地区（sequence~=5）的魔陷区卡片
function c7165085.filter(c)
	return c:IsFacedown() and c:GetSequence()~=5
end
-- 发动时取对象及对象转移校验函数，选择除自身外场上盖放的1张魔陷卡作为对象
function c7165085.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- 【静态诊断 YGO304 / 真实不一致（防御性）】对象转移校验 if chkc then 缺少 chkc~=e:GetHandler() 排除自身，与同函数 IsExistingTarget/SelectTarget 排除自身不一致；通常魔法发动时在场上呈表侧表示会被 IsFacedown() 自然排除，但按转对象校验规范仍应补上 chkc~=e:GetHandler()
	if chkc then return chkc:IsLocation(LOCATION_SZONE) and c7165085.filter(chkc) end
	-- 发动条件检查：确认除自身外双方魔陷区存在至少1张符合条件的里侧卡可成为对象
	if chk==0 then return Duel.IsExistingTarget(c7165085.filter,tp,LOCATION_SZONE,LOCATION_SZONE,1,e:GetHandler()) end
	e:SetProperty(EFFECT_FLAG_CARD_TARGET)
	-- 提示操作玩家选择里侧表示的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEDOWN)  --"请选择里侧表示的卡"
	-- 让发动玩家从双方魔陷区选择1张除自身外符合条件的里侧卡并设为效果对象
	Duel.SelectTarget(tp,c7165085.filter,tp,LOCATION_SZONE,LOCATION_SZONE,1,1,e:GetHandler())
end
-- 效果处理函数：确认对象并翻开，若为陷阱卡则尝试强制发动或破坏，最后将本卡洗回卡组
function c7165085.activate(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取发动时指定的对象卡 tc
	local tc=Duel.GetFirstTarget()
	if not tc:IsRelateToEffect(e) or tc:IsFaceup() then
		if c:IsRelateToEffect(e) and e:IsHasType(EFFECT_TYPE_ACTIVATE) then
			-- 对象无效或已翻开时，若本卡仍与效果关联且为卡片发动，将本卡返回持有者卡组并洗牌（注：多余的第5、6参数会被 ocgcore 忽略）
			Duel.SendtoDeck(c,nil,SEQ_DECKSHUFFLE,REASON_EFFECT,tp,true)
		end
		return
	end
	-- 向发动玩家翻开确认对象卡 tc
	Duel.ConfirmCards(tp,tc)
	if tc:IsType(TYPE_TRAP) then
		local te=tc:GetActivateEffect()
		local tep=tc:GetControler()
		if not te then
			-- 对象是陷阱卡但没有可发动效果时，将其翻开为表侧表示
			Duel.ChangePosition(tc,POS_FACEUP)
			-- 尝试以效果破坏该陷阱卡，若未能破坏（返回0）则进入强制送墓分支
			if Duel.Destroy(tc,REASON_EFFECT)==0 then
				-- 若未能以效果破坏，则以规则（REASON_RULE）将其送去墓地
				Duel.SendtoGrave(tc,REASON_RULE)
			end
		else
			local condition=te:GetCondition()
			local cost=te:GetCost()
			local target=te:GetTarget()
			local operation=te:GetOperation()
			if te:GetCode()==EVENT_FREE_CHAIN and te:IsActivatable(tep)
				and (not condition or condition(te,tep,eg,ep,ev,re,r,rp))
				and (not cost or cost(te,tep,eg,ep,ev,re,r,rp,0))
				and (not target or target(te,tep,eg,ep,ev,re,r,rp,0)) then
				-- 强制发动陷阱卡前，先清除当前连锁原本的对象卡
				Duel.ClearTargetCard()
				e:SetProperty(te:GetProperty())
				-- 向双方显示该陷阱卡的卡名提示动画
				Duel.Hint(HINT_CARD,0,tc:GetOriginalCode())
				-- 将该陷阱卡变为表侧表示以模拟发动
				Duel.ChangePosition(tc,POS_FACEUP)
				if tc:GetType()==TYPE_TRAP then
					tc:CancelToGrave(false)
				end
				tc:CreateEffectRelation(te)
				if cost then cost(te,tep,eg,ep,ev,re,r,rp,1) end
				if target then target(te,tep,eg,ep,ev,re,r,rp,1) end
				-- 获取模拟执行 target 后当前连锁新设定的对象卡片组
				local g=Duel.GetChainInfo(0,CHAININFO_TARGET_CARDS)
				local tg=g:GetFirst()
				while tg do
					tg:CreateEffectRelation(te)
					tg=g:GetNext()
				end
				if operation then operation(te,tep,eg,ep,ev,re,r,rp) end
				tc:ReleaseEffectRelation(te)
				tg=g:GetFirst()
				while tg do
					tg:ReleaseEffectRelation(te)
					tg=g:GetNext()
				end
			else
				-- 陷阱卡不满足发动时机/条件/代价/对象时，尝试以效果破坏该陷阱卡
				if Duel.Destroy(tc,REASON_EFFECT)==0 then
					-- 若未能以效果破坏，则以规则（REASON_RULE）将其送去墓地
					Duel.SendtoGrave(tc,REASON_RULE)
				end
			end
		end
	end
	if c:IsRelateToEffect(e) and e:IsHasType(EFFECT_TYPE_ACTIVATE) then
		-- 效果处理完毕后，若本卡仍与效果关联且为卡片发动，将本卡返回持有者卡组并洗牌
		Duel.SendtoDeck(c,nil,SEQ_DECKSHUFFLE,REASON_EFFECT,tp,true)
	end
end
