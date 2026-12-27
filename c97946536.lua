--ゼクトライク－紅黄
-- 效果：
-- 这个卡名在规则上也当作「甲虫装机」卡使用。这个卡名的卡在1回合只能发动1张。
-- ①：可以从手卡以及自己场上的表侧表示的卡之中把1张「甲虫装机」卡送去墓地，从以下效果选择1个发动。
-- ●从卡组选1只「甲虫装机」怪兽特殊召唤或当作装备卡使用给自己场上1只「甲虫装机」怪兽装备。
-- ●从卡组选1张「甲虫装机」装备魔法卡给自己场上1只「甲虫装机」怪兽装备。
function c97946536.initial_effect(c)
	-- 这个卡名在规则上也当作「甲虫装机」卡使用。这个卡名的卡在1回合只能发动1张。①：可以从手卡以及自己场上的表侧表示的卡之中把1张「甲虫装机」卡送去墓地，从以下效果选择1个发动。●从卡组选1只「甲虫装机」怪兽特殊召唤或当作装备卡使用给自己场上1只「甲虫装机」怪兽装备。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(97946536,0))  --"选择怪兽"
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,97946536+EFFECT_COUNT_CODE_OATH)
	e1:SetCost(c97946536.cost)
	e1:SetTarget(c97946536.optg)
	e1:SetOperation(c97946536.opop)
	c:RegisterEffect(e1)
	local e2=e1:Clone()
	e2:SetDescription(aux.Stringid(97946536,1))  --"选择魔法"
	e2:SetTarget(c97946536.eqtg)
	e2:SetOperation(c97946536.eqop)
	c:RegisterEffect(e2)
end
-- 发动代价过滤函数：筛选可作为代价送去墓地的「甲虫装机」卡，要求在手卡或场上表侧表示。
function c97946536.tgcostfilter(c)
	return c:IsSetCard(0x56) and c:IsAbleToGraveAsCost() and (c:IsLocation(LOCATION_HAND) or c:IsFaceup())
end
-- 发动代价函数：向对方提示所选分支效果，从手卡或自己场上表侧表示的「甲虫装机」卡（不含这张卡自身）中选1张送去墓地。
function c97946536.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查是否存在除本卡自身外可作为代价送去墓地的手卡或自己场上表侧表示「甲虫装机」卡。
	if chk==0 then return Duel.IsExistingMatchingCard(c97946536.tgcostfilter,tp,LOCATION_HAND+LOCATION_ONFIELD,0,1,e:GetHandler()) end
	-- 向对方玩家提示自己选择发动的分支效果描述（“选择怪兽”或“选择魔法”）。
	Duel.Hint(HINT_OPSELECTED,1-tp,e:GetDescription())
	-- 向自己玩家显示“请选择要送去墓地的卡”的选择提示。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)  --"请选择要送去墓地的卡"
	-- 让玩家从手卡或自己场上选择1张满足条件的「甲虫装机」卡（排除发动中的这张卡自身，符合通常魔法不能把自己当发动代价的裁定）。
	local g=Duel.SelectMatchingCard(tp,c97946536.tgcostfilter,tp,LOCATION_HAND+LOCATION_ONFIELD,0,1,1,e:GetHandler())
	-- 以代价原因将选中的「甲虫装机」卡送去墓地。
	Duel.SendtoGrave(g,REASON_COST)
end
-- 第1分支的卡组怪兽过滤函数：筛选可特殊召唤（有怪兽区空位时）或可作为装备卡安全放置（有魔陷区空位且有可装备目标时）的「甲虫装机」怪兽。
function c97946536.opfilter(c,e,tp,spchk,eqchk)
	return c:IsSetCard(0x56) and c:IsType(TYPE_MONSTER)
		and (spchk and c:IsCanBeSpecialSummoned(e,0,tp,false,false) or eqchk and c:CheckUniqueOnField(tp) and not c:IsForbidden())
end
-- 装备目标怪兽过滤函数：筛选自己场上表侧表示的「甲虫装机」怪兽。
function c97946536.cfilter(c)
	return c:IsFaceup() and c:IsSetCard(0x56)
end
-- 第1分支的目标检查函数：检查是否能从卡组选出满足特殊召唤或当作装备卡使用条件之一的「甲虫装机」怪兽。
function c97946536.optg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		-- 检查自己主要怪兽区是否有可用空格以支持特殊召唤选项。
		local spchk=Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 检查自己魔法与陷阱区是否有可用空格以支持当作装备卡使用选项。
		local eqchk=Duel.GetLocationCount(tp,LOCATION_SZONE)>0
			-- 检查自己怪兽区是否存在表侧表示的「甲虫装机」怪兽作为装备对象。
			and Duel.IsExistingMatchingCard(c97946536.cfilter,tp,LOCATION_MZONE,0,1,nil)
		-- 确认卡组中存在至少1只满足特召或装备条件的「甲虫装机」怪兽；【注意】此处未设置 SetOperationInfo 标注 CATEGORY_SPECIAL_SUMMON 与 LOCATION_DECK（见第58行诊断）。
		return Duel.IsExistingMatchingCard(c97946536.opfilter,tp,LOCATION_DECK,0,1,nil,e,tp,spchk,eqchk)
	end
end
-- 第1分支的效果处理函数：从卡组选1只「甲虫装机」怪兽，根据可用条件和玩家选择，将其特殊召唤或当作装备卡装备给自己场上1只「甲虫装机」怪兽。
function c97946536.opop(e,tp,eg,ep,ev,re,r,rp)
	-- 向自己玩家显示“请选择要操作的卡”的选择提示。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_OPERATECARD)  --"请选择要操作的卡"
	-- 结算时重新检查自己怪兽区是否有空位可进行特殊召唤。
	local spchk=Duel.GetLocationCount(tp,LOCATION_MZONE)>0
	-- 结算时重新检查自己魔陷区是否有空位。
	local eqchk=Duel.GetLocationCount(tp,LOCATION_SZONE)>0
		-- 结算时重新检查自己怪兽区是否仍有表侧表示「甲虫装机」怪兽可供装备。
		and Duel.IsExistingMatchingCard(c97946536.cfilter,tp,LOCATION_MZONE,0,1,nil)
	-- 让玩家从卡组选择1只满足当前可用选项条件的「甲虫装机」怪兽。
	local g=Duel.SelectMatchingCard(tp,c97946536.opfilter,tp,LOCATION_DECK,0,1,1,nil,e,tp,spchk,eqchk)
	local tc=g:GetFirst()
	if tc then
		if tc:IsCanBeSpecialSummoned(e,0,tp,false,false) and spchk
			-- 若所选怪兽可特召且也有可用装备条件，则弹出选项让玩家选择“特殊召唤”（系统文本1152）或“当作装备卡”。
			and (not eqchk or Duel.SelectOption(tp,1152,aux.Stringid(97946536,2))==0) then  --"当作装备卡"
			-- 【真实缺陷/YGO266】本分支包含「从卡组把怪兽特殊召唤」的处理，但 e1 既未在 SetCategory 中声明 CATEGORY_SPECIAL_SUMMON/CATEGORY_DECKDES，也未在 optg 中调用 Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_DECK)。实际影响：对照灰流丽(c14558127)脚本，其发动条件依赖 GetOperationInfo(ev,CATEGORY_SPECIAL_SUMMON) 的 dv2 含 LOCATION_DECK 或 IsHasCategory(CATEGORY_DECKDES)，缺少声明会导致《灰流丽》无法连锁本卡的第1分支效果。正确做法：为 e1 补上 CATEGORY_SPECIAL_SUMMON（及按需 CATEGORY_DECKDES）并在 optg 中设置对应的 SetOperationInfo。
			Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)
		else
			-- 向自己玩家显示“请选择要装备的卡”的选择提示。
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)  --"请选择要装备的卡"
			-- 让玩家从自己怪兽区选择1只表侧表示「甲虫装机」怪兽作为装备对象。
			local sg=Duel.SelectMatchingCard(tp,c97946536.cfilter,tp,LOCATION_MZONE,0,1,1,nil)
			local sc=sg:GetFirst()
			if sc then
				-- 将卡组选出的「甲虫装机」怪兽当作装备卡装备给选中的怪兽，若装备失败则中止后续效果注册。
				if not Duel.Equip(tp,tc,sc) then return end
				-- 为当作装备卡使用的怪兽注册装备对象限制效果（仅可装备给该次选定的那只怪兽），不会被无效且离场/里侧等情况重置。
				local e1=Effect.CreateEffect(e:GetHandler())
				e1:SetType(EFFECT_TYPE_SINGLE)
				e1:SetCode(EFFECT_EQUIP_LIMIT)
				e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
				e1:SetLabelObject(sc)
				e1:SetValue(c97946536.eqlimit)
				e1:SetReset(RESET_EVENT+RESETS_STANDARD)
				tc:RegisterEffect(e1)
			end
		end
	end
end
-- 第2分支的卡组装备魔法过滤函数：筛选可安全放置且自己场上存在其合法装备目标的「甲虫装机」装备魔法卡。
function c97946536.eqfilter(c,tp)
	return c:IsSetCard(0x56) and c:IsType(TYPE_EQUIP) and c:CheckUniqueOnField(tp) and not c:IsForbidden()
		-- 检查自己怪兽区是否存在可被该装备魔法卡合法装备的「甲虫装机」怪兽。
		and Duel.IsExistingMatchingCard(c97946536.tgfilter,tp,LOCATION_MZONE,0,1,nil,c)
end
-- 第2分支的装备对象过滤函数：筛选自己场上表侧表示、属于「甲虫装机」且符合指定装备魔法卡装备条件的怪兽。
function c97946536.tgfilter(c,eqc)
	return c:IsFaceup() and c:IsSetCard(0x56) and eqc:CheckEquipTarget(c)
end
-- 第2分支的目标检查函数：检查自己魔陷区是否有空位且卡组存在满足条件的「甲虫装机」装备魔法卡。
function c97946536.eqtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己魔法与陷阱区是否有可用空格。
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_SZONE)>0
		-- 确认卡组中存在至少1张可合法装备的「甲虫装机」装备魔法卡。
		and Duel.IsExistingMatchingCard(c97946536.eqfilter,tp,LOCATION_DECK,0,1,nil,tp) end
end
-- 第2分支的效果处理函数：若魔陷区仍有空位，则从卡组选1张「甲虫装机」装备魔法卡装备给自己场上1只符合条件的「甲虫装机」怪兽。
function c97946536.eqop(e,tp,eg,ep,ev,re,r,rp)
	-- 向自己玩家显示“请选择要装备的卡”的选择提示（冗余重复调用，后续第91行会再次覆盖）。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)  --"请选择要装备的卡"
	-- 结算时确认自己魔法与陷阱区仍有可用空格。
	if Duel.GetLocationCount(tp,LOCATION_SZONE)>0 then
		-- 向自己玩家显示“请选择要装备的卡”的选择提示。
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)  --"请选择要装备的卡"
		-- 让玩家从卡组中选择1张满足装备条件的「甲虫装机」装备魔法卡。
		local ec=Duel.SelectMatchingCard(tp,c97946536.eqfilter,tp,LOCATION_DECK,0,1,1,nil,tp):GetFirst()
		if ec then
			-- 向自己玩家显示“请选择要装备的卡”的选择提示。
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)  --"请选择要装备的卡"
			-- 让玩家从自己怪兽区中选择1只可被该装备魔法合法装备的「甲虫装机」怪兽。
			local tc=Duel.SelectMatchingCard(tp,c97946536.tgfilter,tp,LOCATION_MZONE,0,1,1,nil,ec):GetFirst()
			-- 将选中的装备魔法卡装备给选中的「甲虫装机」怪兽。
			Duel.Equip(tp,ec,tc)
		end
	end
end
-- 装备对象限制的判定函数：仅允许装备在 LabelObject 记录的那只怪兽上。
function c97946536.eqlimit(e,c)
	return c==e:GetLabelObject()
end
