--トリックスター・フェス
-- 效果：
-- 这个卡名的卡在1回合只能发动1张，这张卡发动的回合，自己不是「淘气仙星」怪兽不能召唤·特殊召唤。
-- ①：在自己场上把2只「淘气仙星衍生物」（天使族·光·1星·攻/守0）特殊召唤。
-- ②：从额外卡组特殊召唤的自己场上的「淘气仙星」怪兽被战斗·效果破坏的场合，可以作为代替把墓地的这张卡除外。
function c62481203.initial_effect(c)
	-- 这个卡名的卡在1回合只能发动1张，①：在自己场上把2只「淘气仙星衍生物」（天使族·光·1星·攻/守0）特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_TOKEN)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,62481203+EFFECT_COUNT_CODE_OATH)
	e1:SetCost(c62481203.cost)
	e1:SetTarget(c62481203.target)
	e1:SetOperation(c62481203.activate)
	c:RegisterEffect(e1)
	-- ②：从额外卡组特殊召唤的自己场上的「淘气仙星」怪兽被战斗·效果破坏的场合，可以作为代替把墓地的这张卡除外。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_CONTINUOUS+EFFECT_TYPE_FIELD)
	e2:SetCode(EFFECT_DESTROY_REPLACE)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetTarget(c62481203.reptg)
	e2:SetValue(c62481203.repval)
	e2:SetOperation(c62481203.repop)
	c:RegisterEffect(e2)
	-- 注册自定义通常召唤活动计数器（代号62481203），用counterfilter过滤非「淘气仙星」怪兽的召唤（不含盖放）
	Duel.AddCustomActivityCounter(62481203,ACTIVITY_SUMMON,c62481203.counterfilter)
	-- 注册自定义特殊召唤活动计数器（代号62481203），用counterfilter过滤非「淘气仙星」怪兽的特召；【提示/YGO346】counterfilter未校验IsFaceup()，若以里侧守备表示特召「淘气仙星」怪兽，按OCG裁定里侧怪兽不具备公开字段，应视为非「淘气仙星」特召，但当前写法可能按原卡数据放行，建议补充c:IsFaceup()
	Duel.AddCustomActivityCounter(62481203,ACTIVITY_SPSUMMON,c62481203.counterfilter)
end
-- 自定义活动计数器过滤函数：判断怪兽是否属于「淘气仙星」字段（0xfb），返回false时计数器加1；【提示/YGO346】用于ACTIVITY_SPSUMMON时缺少c:IsFaceup()判定，对里侧特召的边界裁定不严谨，建议改为return c:IsFaceup() and c:IsSetCard(0xfb)（或按ACTIVITY_SUMMON/ACTIVITY_SPSUMMON拆开）
function c62481203.counterfilter(c)
	return c:IsSetCard(0xfb)
end
-- 发动代价函数：检查本回合是否未召唤·特殊召唤过「淘气仙星」以外的怪兽，并施加本回合召唤·特召自肃
function c62481203.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查本回合自己是否未召唤过「淘气仙星」以外的怪兽（计数器为0）
	if chk==0 then return Duel.GetCustomActivityCount(62481203,tp,ACTIVITY_SUMMON)==0
		-- 检查本回合自己是否未特殊召唤过「淘气仙星」以外的怪兽（计数器为0）
		and Duel.GetCustomActivityCount(62481203,tp,ACTIVITY_SPSUMMON)==0 end
	-- 这张卡发动的回合，自己不是「淘气仙星」怪兽不能召唤·特殊召唤。
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET+EFFECT_FLAG_OATH)
	e1:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
	e1:SetReset(RESET_PHASE+PHASE_END)
	e1:SetTargetRange(1,0)
	e1:SetTarget(c62481203.sumlimit)
	-- 向自己注册本回合不能特殊召唤「淘气仙星」以外怪兽的誓约限制效果
	Duel.RegisterEffect(e1,tp)
	local e2=e1:Clone()
	e2:SetCode(EFFECT_CANNOT_SUMMON)
	-- 向自己注册本回合不能召唤「淘气仙星」以外怪兽的誓约限制效果
	Duel.RegisterEffect(e2,tp)
end
-- 召唤·特殊召唤限制过滤函数：禁止召唤·特召字段不含「淘气仙星」（0xfb）的怪兽
function c62481203.sumlimit(e,c,sump,sumtype,sumpos,targetp,se)
	return not c:IsSetCard(0xfb)
end
-- 发动目标与合法性检查：确认不受青眼精灵龙限制、自己怪兽区至少有2个空位，且可特殊召唤「淘气仙星衍生物」
function c62481203.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检测【青眼精灵龙】(59822133)的怪兽效果是否生效中。禁止双方同时特殊召唤2只以上怪兽
	if chk==0 then return not Duel.IsPlayerAffectedByEffect(tp,59822133)
		-- 检查自己怪兽区是否有2个以上的空位
		and Duel.GetLocationCount(tp,LOCATION_MZONE)>1
		-- 检查自己是否可以特殊召唤「淘气仙星衍生物」（天使族·光·1星·攻/守0）
		and Duel.IsPlayerCanSpecialSummonMonster(tp,51208047,0xfb,TYPES_TOKEN_MONSTER,0,0,1,RACE_FAIRY,ATTRIBUTE_LIGHT) end
	-- 设置操作信息：本次效果预计生成2只衍生物
	Duel.SetOperationInfo(0,CATEGORY_TOKEN,nil,2,0,0)
	-- 设置操作信息：本次效果预计特殊召唤2只怪兽
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,2,0,0)
end
-- 效果处理函数：若仍可同时特召2只衍生物且怪兽区空位充足，则在自己场上特殊召唤2只「淘气仙星衍生物」
function c62481203.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 检测【青眼精灵龙】(59822133)的怪兽效果是否生效中。禁止双方同时特殊召唤2只以上怪兽
	if Duel.IsPlayerAffectedByEffect(tp,59822133) then return end
	-- 再次检查自己怪兽区是否有2个以上的空位
	if Duel.GetLocationCount(tp,LOCATION_MZONE)>1
		-- 再次检查自己是否可以特殊召唤「淘气仙星衍生物」
		and Duel.IsPlayerCanSpecialSummonMonster(tp,51208047,0xfb,TYPES_TOKEN_MONSTER,0,0,1,RACE_FAIRY,ATTRIBUTE_LIGHT) then
		for i=1,2 do
			-- 在内部创建1只「淘气仙星衍生物」（卡号62481204）
			local token=Duel.CreateToken(tp,62481204)
			-- 将创建的衍生物以表侧攻击表示特殊召唤到自己场上（分解步骤，需配合SpecialSummonComplete使用）
			Duel.SpecialSummonStep(token,0,tp,tp,false,false,POS_FACEUP)
		end
		-- 完成2只衍生物的同时特殊召唤结算
		Duel.SpecialSummonComplete()
	end
end
-- 代破目标过滤函数：判定是否为自己场上表侧表示、从额外卡组特召的「淘气仙星」怪兽，且即将因战斗或效果破坏而非已被代破
function c62481203.repfilter(c,tp)
	return c:IsFaceup() and c:IsControler(tp) and c:IsLocation(LOCATION_MZONE) and c:IsSummonLocation(LOCATION_EXTRA) and c:IsSetCard(0xfb)
		and c:IsReason(REASON_BATTLE+REASON_EFFECT) and not c:IsReason(REASON_REPLACE)
end
-- 代破目标函数：检查存在符合条件的待破坏怪兽且墓地中的这张卡可被除外，并询问玩家是否适用代破
function c62481203.reptg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return eg:IsExists(c62481203.repfilter,1,nil,tp) and e:GetHandler():IsAbleToRemove() end
	-- 弹窗询问自己是否适用这张卡的代替破坏效果
	return Duel.SelectEffectYesNo(tp,e:GetHandler(),96)
end
-- 代破适用范围判定函数：确认某张卡是否满足本卡的代破条件
function c62481203.repval(e,c)
	return c62481203.repfilter(c,e:GetHandlerPlayer())
end
-- 代破处理函数：将墓地的这张卡除外以代替破坏
function c62481203.repop(e,tp,eg,ep,ev,re,r,rp)
	-- 将墓地中的这张卡以表侧表示除外，作为效果代替破坏的处理
	Duel.Remove(e:GetHandler(),POS_FACEUP,REASON_EFFECT+REASON_REPLACE)
end
