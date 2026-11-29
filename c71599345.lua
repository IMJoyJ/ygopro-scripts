--パワー・オブ・ザ・デュエリスト
local s,id,o=GetID()
-- 初始化卡片，注册发动效果e1并设置全局连锁监听效果ge1以记录怪兽效果属性
function s.initial_effect(c)
	-- 这个卡名的卡在1回合只能发动1张。①：可以从以下效果选择1个，宣言对应数量的属性发动（场上1只怪兽除外：2个；自己抽2张后选1张手卡丢弃：3个；场上2张表侧表示卡的效果无效：4个）。这个回合的结束阶段，若宣言的属性的怪兽效果未在自己的怪兽区域·墓地全部发动过，自己场上的卡全部送去墓地。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_REMOVE|CATEGORY_DRAW|CATEGORY_HANDES_SELF|CATEGORY_DISABLE)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetCountLimit(1,id+EFFECT_COUNT_CODE_OATH)
	e1:SetTarget(s.target)
	e1:SetOperation(s.activate)
	c:RegisterEffect(e1)
	if not s.global_check then
		s.global_check=true
		-- 发动时从3个选项中选择1个并宣言对应数量（2～4个）的属性，适用对应的除外、抽卡丢弃或效果无效化处理。
		local ge1=Effect.CreateEffect(c)
		ge1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
		ge1:SetCode(EVENT_CHAIN_SOLVED)
		ge1:SetOperation(s.checkop)
		-- 注册全局持续效果ge1，用于监听双方连锁处理结束事件
		Duel.RegisterEffect(ge1,0)
	end
end
-- 全局事件处理函数：记录玩家在怪兽区或墓地发动过的怪兽效果的属性
function s.checkop(e,tp,eg,ep,ev,re,r,rp)
	if re:IsActiveType(TYPE_MONSTER) then
		-- 获取当前连锁效果的发动位置与触发时的怪兽属性
		local loc,attr=Duel.GetChainInfo(ev,CHAININFO_TRIGGERING_LOCATION,CHAININFO_TRIGGERING_ATTRIBUTE)
		if (loc&LOCATION_MZONE+LOCATION_GRAVE)~=0 then
			-- 获取该玩家本回合已记录的属性位掩码标识值
			local label=Duel.GetFlagEffectLabel(rp,id)
			if label then
				-- 将新发动的怪兽属性按位或合并并更新该玩家的标识值
				Duel.SetFlagEffectLabel(rp,id,label|attr)
			else
				-- 若该玩家本回合尚无记录，则注册持续至回合结束的属性标识效果
				Duel.RegisterFlagEffect(rp,id,RESET_PHASE+PHASE_END,0,1,attr)
			end
		end
	end
end
-- 发动目标检测与处理函数：检查可选效果、让玩家选择效果分支并宣言属性，同时设置操作信息
function s.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return e:GetLabel()==2 and chkc:IsLocation(LOCATION_MZONE) and chkc:IsAbleToRemove() end
	-- 检查场上是否存在可作为对象除外的怪兽（对应选项1）
	local b1=Duel.IsExistingTarget(Card.IsAbleToRemove,tp,LOCATION_MZONE,LOCATION_MZONE,1,nil)
	-- 检查发动玩家是否可以抽2张卡（对应选项2）
	local b2=Duel.IsPlayerCanDraw(tp,2)
	-- 检查场上除自身外是否存在至少2张可被无效的表侧表示卡（对应选项3）
	local b3=Duel.IsExistingMatchingCard(aux.NegateAnyFilter,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,2,e:GetHandler())
	if chk==0 then return b1 or b2 or b3 end
	-- 弹出选项菜单让发动玩家选择要适用的效果分支（返回2、3或4）
	local op=aux.SelectFromOptions(tp,
			{b1,aux.Stringid(id,1),2},
			{b2,aux.Stringid(id,2),3},
			{b3,aux.Stringid(id,3),4})
	-- 发送选择提示，提示玩家选择要宣言的属性
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATTRIBUTE)  --"请选择要宣言的属性"
	-- 让玩家宣言与所选选项数值相同数量的属性（2、3或4个）
	local att=Duel.AnnounceAttribute(tp,op,ATTRIBUTE_ALL)
	e:SetLabel(op,att)
	if op==2 then
		if e:IsCostChecked() then
			e:SetCategory(CATEGORY_REMOVE)
			e:SetProperty(EFFECT_FLAG_CARD_TARGET)
		end
		-- 发送选择提示，提示玩家选择要除外的怪兽
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)  --"请选择要除外的卡"
		-- 从双方怪兽区选择1只可除外的怪兽作为对象
		local g=Duel.SelectTarget(tp,Card.IsAbleToRemove,tp,LOCATION_MZONE,LOCATION_MZONE,1,1,nil)
		-- 设置除外效果的连锁操作信息
		Duel.SetOperationInfo(0,CATEGORY_REMOVE,g,1,0,0)
	elseif op==3 then
		if e:IsCostChecked() then
			e:SetCategory(CATEGORY_DRAW+CATEGORY_HANDES_SELF)
			e:SetProperty(0)
		end
		-- 将当前连锁的对象玩家设置为发动玩家tp
		Duel.SetTargetPlayer(tp)
		-- 将当前连锁的对象参数设置为抽卡数量2
		Duel.SetTargetParam(2)
		-- 设置抽2张卡的操作信息
		Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,2)
		-- 设置丢弃1张手卡的操作信息
		Duel.SetOperationInfo(0,CATEGORY_HANDES_SELF,nil,0,tp,1)
	elseif op==4 then
		if e:IsCostChecked() then
			e:SetCategory(CATEGORY_DISABLE)
			e:SetProperty(0)
		end
		-- 获取双方场上除自身外所有可被无效的表侧表示卡组
		local g=Duel.GetMatchingGroup(aux.NegateAnyFilter,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,e:GetHandler())
		-- 设置使场上2张卡效果无效的操作信息
		Duel.SetOperationInfo(0,CATEGORY_DISABLE,g,2,0,0)
	end
end
-- 效果处理函数：根据所选分支执行除外、抽卡后丢弃或无效2张卡，并预约结束阶段的送墓检测效果
function s.activate(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local op,att=e:GetLabel()
	if op==2 then
		-- 获取效果选取的对象怪兽卡
		local tc=Duel.GetFirstTarget()
		if tc and tc:IsRelateToChain() then
			-- 将对象怪兽以表侧表示效果除外
			Duel.Remove(tc,POS_FACEUP,REASON_EFFECT)
		end
	elseif op==3 then
		-- 获取当前连锁的对象玩家
		local p=Duel.GetChainInfo(0,CHAININFO_TARGET_PLAYER)
		-- 获取当前连锁的对象参数（抽卡数量）
		local d=Duel.GetChainInfo(0,CHAININFO_TARGET_PARAM)
		-- 让对象玩家抽指定数量的卡，并判断是否成功抽足该数量
		if Duel.Draw(p,d,REASON_EFFECT)==d then
			-- 发送选择提示，提示玩家选择要丢弃的手卡
			Duel.Hint(HINT_SELECTMSG,p,HINTMSG_DISCARD)  --"请选择要丢弃的手牌"
			-- 从手卡中选择1张可作为效果丢弃的卡
			local dg=Duel.SelectMatchingCard(p,Card.IsDiscardable,p,LOCATION_HAND,0,1,1,nil,REASON_EFFECT+REASON_DISCARD)
			if dg:GetCount()>0 then
				-- 中断当前效果处理，使之后的丢弃视为不同时处理
				Duel.BreakEffect()
				-- 洗切玩家的手卡
				Duel.ShuffleHand(p)
				-- 将选中的手卡作为效果丢弃送去墓地
				Duel.SendtoGrave(dg,REASON_EFFECT+REASON_DISCARD,p)
			end
		end
	elseif op==4 then
		-- 获取双方场上除自身外所有可被无效的表侧表示卡组
		local g=Duel.GetMatchingGroup(aux.NegateAnyFilter,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,aux.ExceptThisCard(e))
		if g:GetCount()>=2 then
			-- 发送选择提示，提示玩家选择要无效的卡
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DISABLE)  --"请选择要无效的卡"
			local ng=g:Select(tp,2,2,nil)
			-- 对选中的2张卡播放被选定动画提示
			Duel.HintSelection(ng)
			-- 遍历选中的2张卡，逐一进行效果无效化处理
			for tc in aux.Next(ng) do
				if tc:IsCanBeDisabledByEffect(e) then
					-- 使与该卡相关的正在处理的连锁无效化
					Duel.NegateRelatedChain(tc,RESET_TURN_SET)
					-- 使选中的表侧表示卡自身的效果无效
					local e1=Effect.CreateEffect(c)
					e1:SetType(EFFECT_TYPE_SINGLE)
					e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
					e1:SetCode(EFFECT_DISABLE)
					e1:SetReset(RESET_EVENT+RESETS_STANDARD)
					tc:RegisterEffect(e1)
					-- 使选中的表侧表示卡在场上发动的效果无效化
					local e2=Effect.CreateEffect(c)
					e2:SetType(EFFECT_TYPE_SINGLE)
					e2:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
					e2:SetCode(EFFECT_DISABLE_EFFECT)
					e2:SetValue(RESET_TURN_SET)
					e2:SetReset(RESET_EVENT+RESETS_STANDARD)
					tc:RegisterEffect(e2)
					if tc:IsType(TYPE_TRAPMONSTER) then
						-- 若选中的卡为陷阱怪兽，同时无效其陷阱怪兽效果
						local e3=Effect.CreateEffect(c)
						e3:SetType(EFFECT_TYPE_SINGLE)
						e3:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
						e3:SetCode(EFFECT_DISABLE_TRAPMONSTER)
						e3:SetReset(RESET_EVENT+RESETS_STANDARD)
						tc:RegisterEffect(e3)
					end
				end
			end
		end
	end
	local p=tp
	if op==3 then
		-- 获取抽卡丢弃分支对应的对象玩家作为结束阶段检测的承担玩家
		p=Duel.GetChainInfo(0,CHAININFO_TARGET_PLAYER)
	end
	-- 这个回合的结束阶段，若宣言的属性的怪兽效果没有在自己的怪兽区域·墓地全部发动过，自己场上的卡全部送去墓地。
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e1:SetCode(EVENT_PHASE+PHASE_END)
	e1:SetCountLimit(1)
	e1:SetOperation(s.tgop)
	e1:SetLabel(att)
	e1:SetReset(RESET_PHASE+PHASE_END)
	-- 为承担玩家p注册在结束阶段触发的持续效果e1
	Duel.RegisterEffect(e1,p)
end
-- 结束阶段处理函数：检查宣言的属性是否全部发动过，未全部发动则将自己场上所有卡送去墓地
function s.tgop(e,tp,eg,ep,ev,re,r,rp)
	local p=e:GetOwnerPlayer()
	-- 获取玩家p本回合在怪兽区·墓地发动过的怪兽属性标识值
	local label=Duel.GetFlagEffectLabel(p,id)
	if not label or label&e:GetLabel()~=e:GetLabel() then
		-- 显示本卡的卡图提示以表明触发了结束阶段惩罚效果
		Duel.Hint(HINT_CARD,0,id)
		-- 获取玩家p场上所有可送去墓地的卡
		local g=Duel.GetMatchingGroup(Card.IsAbleToGrave,p,LOCATION_ONFIELD,0,nil)
		-- 将玩家p场上的卡因规则送去墓地
		Duel.SendtoGrave(g,REASON_RULE,p)
	end
end
