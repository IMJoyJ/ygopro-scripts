--武装転生
-- 效果：
-- ①：把最多有自己墓地的装备魔法卡以及持有把自身当作装备卡使用来装备效果的陷阱卡数量的「武装转生衍生物」（战士族·光·1星·攻/守500）在自己场上特殊召唤。那之后，以下可以适用。这个回合，自己不能把怪兽特殊召唤。
-- ●包含这张卡的自己的魔法与陷阱区域的卡全部破坏。那之后，装备魔法卡以及持有把自身当作装备卡使用来装备效果的陷阱卡从自己墓地尽可能到自己场上盖放。把陷阱卡盖放的场合，那些在盖放的回合也能发动。
local s,id,o=GetID()
-- 注册「武装转生」的唯一发动效果e1
function s.initial_effect(c)
	-- ①：把最多有自己墓地的装备魔法卡以及持有把自身当作装备卡使用来装备效果的陷阱卡数量的「武装转生衍生物」（战士族·光·1星·攻/守500）在自己场上特殊召唤。那之后，以下可以适用。这个回合，自己不能把怪兽特殊召唤。●包含这张卡的自己的魔法与陷阱区域的卡全部破坏。那之后，装备魔法卡以及持有把自身当作装备卡使用来装备效果的陷阱卡从自己墓地尽可能到自己场上盖放。把陷阱卡盖放的场合，那些在盖放的回合也能发动。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))  --"发动"
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_TOKEN+CATEGORY_SSET)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetTarget(s.target)
	e1:SetOperation(s.activate)
	c:RegisterEffect(e1)
end
-- 效果属性过滤：判断该效果是否含有CATEGORY_EQUIP分类（用于识别能把自己当作装备卡装备的陷阱）
function s.equip_filter(e)
	return e:IsHasCategory(CATEGORY_EQUIP)
end
-- 过滤函数：筛选装备魔法卡，或原本效果中包含把自身当作装备卡使用来装备的陷阱卡
function s.eqfilter(c)
	return c:IsType(TYPE_EQUIP) or c:IsType(TYPE_TRAP) and c:IsOriginalEffectProperty(s.equip_filter)
end
-- 发动目标函数：检查墓地是否存在符合条件的卡、自己怪兽区有空位且能特招「武装转生衍生物」，并登记衍生物与特殊召唤操作信息
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己墓地是否存在至少1张装备魔法或可自装备陷阱，且自己怪兽区至少有1个空位
	if chk==0 then return Duel.IsExistingMatchingCard(s.eqfilter,tp,LOCATION_GRAVE,0,1,nil) and Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 检查自己是否可以特殊召唤「武装转生衍生物」（战士族·光·1星·攻/守500）
		and Duel.IsPlayerCanSpecialSummonMonster(tp,id+o,0,TYPES_TOKEN_MONSTER,500,500,1,RACE_WARRIOR,ATTRIBUTE_LIGHT) end
	-- 登记产生1只衍生物的操作信息（CATEGORY_TOKEN）
	Duel.SetOperationInfo(0,CATEGORY_TOKEN,nil,1,0,0)
	-- 登记特殊召唤1只怪兽的操作信息（CATEGORY_SPECIAL_SUMMON）
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,0,0)
end
-- 过滤函数：筛选位于通常魔法与陷阱区域（序号0-4，不含场地区域）的卡片
function s.desfilter(c)
	return c:GetSequence()<5
end
-- 过滤函数：筛选可盖放且符合eqfilter条件的卡片
function s.eqfilter2(c)
	return c:IsSSetable() and s.eqfilter(c)
end
-- 发动效果处理：先按自己墓地相关卡数与空位数上限逐只特殊召唤衍生物，再在符合条件时询问是否破坏自己魔陷区全部卡并尽可能盖放墓地中的相关卡
function s.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 获取自己主要怪兽区域的可用空位数量
	local ft=Duel.GetLocationCount(tp,LOCATION_MZONE)
	-- 统计自己墓地中装备魔法卡及可自装备陷阱卡的总数量
	local ct=Duel.GetMatchingGroupCount(s.eqfilter,tp,LOCATION_GRAVE,0,nil)
	if ft>ct then ft=ct end
	-- 确认实际可特殊召唤数量大于0且当前仍可特殊召唤「武装转生衍生物」
	if ft>0 and Duel.IsPlayerCanSpecialSummonMonster(tp,id+o,0,TYPES_TOKEN_MONSTER,500,500,1,RACE_WARRIOR,ATTRIBUTE_LIGHT) then
		-- 检测【青眼精灵龙】(59822133)的怪兽效果是否生效中。禁止双方同时特殊召唤2只以上怪兽
		if Duel.IsPlayerAffectedByEffect(tp,59822133) then ft=1 end
		local ctn=true
		while ft>0 and ctn do
			-- 生成1张「武装转生衍生物」（卡号id+o）
			local token=Duel.CreateToken(tp,id+o)
			-- 分步将衍生物表侧表示特殊召唤到自己场上
			Duel.SpecialSummonStep(token,0,tp,tp,false,false,POS_FACEUP)
			ft=ft-1
			-- 若已达上限或玩家选择不再继续，则结束特殊召唤循环
			if ft<=0 or not Duel.SelectYesNo(tp,aux.Stringid(id,1)) then ctn=false end  --"是否继续特殊召唤衍生物？"
		end
		-- 统一完成本次分步特殊召唤（使所有衍生物视为同时特殊召唤成功）
		Duel.SpecialSummonComplete()
		local c=e:GetHandler()
		if c:IsRelateToChain() then
			-- 获取自己魔法与陷阱区域（不含场地）的全部卡片
			local dg=Duel.GetMatchingGroup(s.desfilter,tp,LOCATION_SZONE,0,nil)
			-- 检查自己魔陷区有卡可破坏，且自己墓地仍存在符合eqfilter条件的卡
			if dg:GetCount()>0 and Duel.IsExistingMatchingCard(s.eqfilter,tp,LOCATION_GRAVE,0,1,nil)
				-- 询问玩家是否适用后续的破坏并盖放效果
				and Duel.SelectYesNo(tp,aux.Stringid(id,2)) then  --"是否适用以下效果？"
				-- 中断效果处理，使衍生物特殊召唤与后续破坏魔陷区视为不同时处理
				Duel.BreakEffect()
				-- 【真实分类遗漏/Warning】此处调用了Duel.Destroy破坏自己魔陷区包含自身在内的全部卡，但效果e1的SetCategory仅写了SPECIAL_SUMMON+TOKEN+SSET而未包含CATEGORY_DESTROY；因属可选分支，target中不设破坏OperationInfo合理，但SetCategory仍建议补上CATEGORY_DESTROY以免依分类判定的效果漏检
				if Duel.Destroy(dg,REASON_EFFECT)>0 and Duel.GetOperatedGroup():IsContains(c) then
					-- 从自己墓地获取符合eqfilter2且不受「王家长眠之谷」限制的可盖放卡片组
					local sg=Duel.GetMatchingGroup(aux.NecroValleyFilter(s.eqfilter2),tp,LOCATION_GRAVE,0,nil)
					-- 获取破坏后自己魔法与陷阱区域的可用空位数量
					local count=Duel.GetLocationCount(tp,LOCATION_SZONE)
					if count>sg:GetCount() then count=sg:GetCount() end
					-- 向自己发送选择提示：请选择要盖放的卡
					Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SET)  --"请选择要盖放的卡"
					local tg=sg:Select(tp,count,count,nil)
					-- 中断效果处理，使破坏与后续盖放视为不同时处理
					Duel.BreakEffect()
					-- 将选出的装备魔法/可自装备陷阱卡盖放到自己场上
					Duel.SSet(tp,tg)
					-- 遍历本次被盖放的每一张卡片
					for tc in aux.Next(tg) do
						-- 把陷阱卡盖放的场合，那些在盖放的回合也能发动。
						local e1=Effect.CreateEffect(e:GetHandler())
						e1:SetDescription(aux.Stringid(id,3))  --"适用「武装转生」的效果来发动"
						e1:SetType(EFFECT_TYPE_SINGLE)
						e1:SetCode(EFFECT_TRAP_ACT_IN_SET_TURN)
						e1:SetProperty(EFFECT_FLAG_SET_AVAILABLE)
						e1:SetReset(RESET_EVENT+RESETS_STANDARD)
						tc:RegisterEffect(e1)
					end
				end
			end
		end
	end
	-- 这个回合，自己不能把怪兽特殊召唤。
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e1:SetTargetRange(1,0)
	e1:SetReset(RESET_PHASE+PHASE_END)
	-- 将禁止特殊召唤的玩家誓约效果注册到当前决斗中（对tp生效至回合结束）
	Duel.RegisterEffect(e1,tp)
end
