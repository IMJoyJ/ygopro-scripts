--フォトン・サンクチュアリ
-- 效果：
-- 这张卡发动的回合，自己不是光属性怪兽不能召唤·反转召唤·特殊召唤。
-- ①：在自己场上把2只「光子衍生物」（雷族·光·4星·攻2000/守0）守备表示特殊召唤。这衍生物不能攻击，也不能作为同调素材。
function c17418744.initial_effect(c)
	-- 这张卡发动的回合，自己不是光属性怪兽不能召唤·反转召唤·特殊召唤。①：在自己场上把2只「光子衍生物」（雷族·光·4星·攻2000/守0）守备表示特殊召唤。这衍生物不能攻击，也不能作为同调素材。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCost(c17418744.cost)
	e1:SetTarget(c17418744.target)
	e1:SetOperation(c17418744.activate)
	c:RegisterEffect(e1)
	-- 注册自定义行为计数器：监听本回合通常召唤（不含盖放）是否出现了非光属性怪兽
	Duel.AddCustomActivityCounter(17418744,ACTIVITY_SUMMON,c17418744.counterfilter)
	-- 【边角瑕疵/YGO346】注册自定义行为计数器：监听本回合特殊召唤是否出现了非光属性怪兽；但其过滤函数counterfilter未检查c:IsFaceup()，按OCG裁定里侧特召的怪兽不公开属性，当前脚本里侧特召光属性怪兽时会因读取原始属性而误放行，建议补充c:IsFaceup()判定
	Duel.AddCustomActivityCounter(17418744,ACTIVITY_SPSUMMON,c17418744.counterfilter)
	-- 注册自定义行为计数器：监听本回合反转召唤是否出现了非光属性怪兽
	Duel.AddCustomActivityCounter(17418744,ACTIVITY_FLIPSUMMON,c17418744.counterfilter)
end
-- 计数器过滤函数：检查被召唤/特召/反转召唤的怪兽是否为光属性（用于判定是否满足“不是光属性怪兽不能召唤·反转召唤·特殊召唤”的发动前限制）
function c17418744.counterfilter(c)
	return c:IsAttribute(ATTRIBUTE_LIGHT)
end
-- 发动代价函数：检查本回合自己尚未召唤·特殊召唤·反转召唤过光属性以外的怪兽，并在发动时施加直到回合结束的誓约限制
function c17418744.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动可行性检查：确认本回合尚未召唤过光属性以外的怪兽
	if chk==0 then return Duel.GetCustomActivityCount(17418744,tp,ACTIVITY_SUMMON)==0
		-- 确认本回合尚未特殊召唤过光属性以外的怪兽
		and Duel.GetCustomActivityCount(17418744,tp,ACTIVITY_SPSUMMON)==0
		-- 确认本回合尚未反转召唤过光属性以外的怪兽
		and Duel.GetCustomActivityCount(17418744,tp,ACTIVITY_FLIPSUMMON)==0 end
	-- 这张卡发动的回合，自己不是光属性怪兽不能召唤·反转召唤·特殊召唤。①：在自己场上把2只「光子衍生物」（雷族·光·4星·攻2000/守0）守备表示特殊召唤。
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET+EFFECT_FLAG_OATH)
	e1:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
	e1:SetReset(RESET_PHASE+PHASE_END)
	e1:SetTargetRange(1,0)
	e1:SetTarget(c17418744.sumlimit)
	-- 向自己注册“本回合不能特殊召唤非光属性怪兽”的誓约限制效果e1
	Duel.RegisterEffect(e1,tp)
	local e2=e1:Clone()
	e2:SetCode(EFFECT_CANNOT_SUMMON)
	-- 向自己注册“本回合不能召唤非光属性怪兽”的誓约限制效果e2
	Duel.RegisterEffect(e2,tp)
	local e3=e1:Clone()
	e3:SetCode(EFFECT_CANNOT_FLIP_SUMMON)
	-- 向自己注册“本回合不能反转召唤非光属性怪兽”的誓约限制效果e3
	Duel.RegisterEffect(e3,tp)
end
-- 召唤限制过滤函数：属性掩码0x6f为除光属性(0x10)外的全部属性组合，禁止召唤·反转召唤·特殊召唤这些属性的怪兽
function c17418744.sumlimit(e,c,sump,sumtype,sumpos,targetp,se)
	return c:IsAttribute(0x6f)
end
-- 目标函数：检查未受「青眼精灵龙」限制、自己怪兽区至少有2个空位，且可以守备表示特殊召唤「光子衍生物」
function c17418744.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检测【青眼精灵龙】(59822133)的怪兽效果是否生效中。禁止双方同时特殊召唤2只以上怪兽
	if chk==0 then return not Duel.IsPlayerAffectedByEffect(tp,59822133)
		-- 确认自己怪兽区域至少有2个可用空位（大于1）
		and Duel.GetLocationCount(tp,LOCATION_MZONE)>1
		-- 确认自己可以表侧守备表示特殊召唤「光子衍生物」(17418745，雷族·光·4星·攻2000/守0)
		and Duel.IsPlayerCanSpecialSummonMonster(tp,17418745,0x55,TYPES_TOKEN_MONSTER,2000,0,4,RACE_THUNDER,ATTRIBUTE_LIGHT,POS_FACEUP_DEFENSE) end
	-- 向系统登记特殊召唤2只衍生物的操作信息
	Duel.SetOperationInfo(0,CATEGORY_TOKEN,nil,2,0,0)
	-- 向系统登记特殊召唤2只怪兽的操作信息
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,2,0,0)
end
-- 效果处理函数：若未受「青眼精灵龙」限制、仍有2个以上空位且能特召衍生物，则连续生成并守备表示特召2只「光子衍生物」，分别为其附加不能攻击和不能作为同调素材的限制效果
function c17418744.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 检测【青眼精灵龙】(59822133)的怪兽效果是否生效中。禁止双方同时特殊召唤2只以上怪兽
	if Duel.IsPlayerAffectedByEffect(tp,59822133) then return end
	-- 处理时再次确认自己怪兽区域至少有2个可用空位
	if Duel.GetLocationCount(tp,LOCATION_MZONE)>1
		-- 处理时再次确认可以表侧守备表示特殊召唤「光子衍生物」
		and Duel.IsPlayerCanSpecialSummonMonster(tp,17418745,0x55,TYPES_TOKEN_MONSTER,2000,0,4,RACE_THUNDER,ATTRIBUTE_LIGHT,POS_FACEUP_DEFENSE) then
		for i=1,2 do
			-- 在自己手下创建1只「光子衍生物」(17418745)卡片对象
			local token=Duel.CreateToken(tp,17418745)
			-- 以表侧守备表示将「光子衍生物」分步特殊召唤到自己场上
			Duel.SpecialSummonStep(token,0,tp,tp,false,false,POS_FACEUP_DEFENSE)
			-- 这衍生物不能攻击，
			local e1=Effect.CreateEffect(e:GetHandler())
			e1:SetType(EFFECT_TYPE_SINGLE)
			e1:SetCode(EFFECT_CANNOT_ATTACK)
			e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
			e1:SetReset(RESET_EVENT+RESETS_STANDARD)
			token:RegisterEffect(e1,true)
			-- 也不能作为同调素材。
			local e2=Effect.CreateEffect(e:GetHandler())
			e2:SetType(EFFECT_TYPE_SINGLE)
			e2:SetCode(EFFECT_CANNOT_BE_SYNCHRO_MATERIAL)
			e2:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
			e2:SetValue(1)
			e2:SetReset(RESET_EVENT+RESETS_STANDARD)
			token:RegisterEffect(e2,true)
		end
		-- 结束分步特殊召唤并统一结算2只「光子衍生物」的特殊召唤完成事件
		Duel.SpecialSummonComplete()
	end
end
