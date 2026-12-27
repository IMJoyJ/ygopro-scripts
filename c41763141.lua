--蜃欺龍
-- 效果：
-- 相同种族·属性而等级不同的怪兽×2
-- 这个卡名的②的效果1回合只能使用1次。
-- ①：只要这张卡在怪兽区域存在，对方不能把自己场上的融合怪兽作为效果的对象。
-- ②：这张卡成为融合召唤的素材送去墓地的场合才能发动。从额外卡组把1只融合怪兽守备表示特殊召唤。这个效果特殊召唤的怪兽的效果无效化，结束阶段回到额外卡组。这个回合，自己不是融合怪兽不能从额外卡组特殊召唤。
local s,id,o=GetID()
-- 注册卡片效果入口：启用苏生限制、添加融合召唤手续，并注册①的保护效果与②的融合素材特召效果
function s.initial_effect(c)
	c:EnableReviveLimit()
	-- 设置融合召唤手续：要求2只满足 s.ffilter 条件（相同种族·属性但等级不同）的怪兽
	aux.AddFusionProcFunRep(c,s.ffilter,2,true)
	-- 相同种族·属性而等级不同的怪兽×2 ①：只要这张卡在怪兽区域存在，对方不能把自己场上的融合怪兽作为效果的对象。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_CANNOT_BE_EFFECT_TARGET)
	e1:SetProperty(EFFECT_FLAG_IGNORE_IMMUNE)
	e1:SetRange(LOCATION_MZONE)
	e1:SetTargetRange(LOCATION_MZONE,0)
	e1:SetTarget(s.efftg)
	-- 设定效果对象限制判定函数为 aux.tgoval，仅禁止对方以这些融合怪兽为效果对象
	e1:SetValue(aux.tgoval)
	c:RegisterEffect(e1)
	-- 这个卡名的②的效果1回合只能使用1次。②：这张卡成为融合召唤的素材送去墓地的场合才能发动。从额外卡组把1只融合怪兽守备表示特殊召唤。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))  --"特殊召唤"
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_BE_MATERIAL)
	e2:SetProperty(EFFECT_FLAG_DELAY)
	e2:SetCountLimit(1,id)
	e2:SetCondition(s.spcon)
	e2:SetTarget(s.sptg)
	e2:SetOperation(s.spop)
	c:RegisterEffect(e2)
end
-- 辅助过滤函数：检查素材怪兽的融合属性与种族是否与指定值相同
function s.matchfilter(c,attr,race)
	return c:IsFusionAttribute(attr) and c:IsRace(race)
end
-- 融合素材过滤函数：要求素材怪兽有等级且与已选素材同种族同融合属性但等级不同
function s.ffilter(c,fc,sub,mg,sg)
	-- 若尚未选择其他素材（sg为空或除当前卡外无其他卡），则直接允许作为首个素材候选项
	return (not sg or sg:FilterCount(aux.TRUE,c)==0
			or (sg:IsExists(s.matchfilter,#sg-1,c,c:GetFusionAttribute(),c:GetRace())
				and not sg:IsExists(Card.IsLevel,1,c,c:GetLevel())))
		and c:IsLevelAbove(1)
end
-- ①效果适用范围过滤函数：仅影响融合怪兽
function s.efftg(e,c)
	return c:IsType(TYPE_FUSION)
end
-- ②效果发动条件：确认这张卡在墓地、作为融合召唤素材送墓且不是以返回墓地方式进入墓地
function s.spcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	return c:IsLocation(LOCATION_GRAVE) and r==REASON_FUSION and not c:IsReason(REASON_RETURN)
end
-- 额外卡组特召过滤函数：筛选可从额外卡组以表侧守备表示特殊召唤的融合怪兽
function s.spfilter(c,e,tp)
	return c:IsType(TYPE_FUSION) and c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP_DEFENSE)
		-- 检查自己场上是否有可用于从额外卡组特殊召唤该融合怪兽的空位
		and Duel.GetLocationCountFromEx(tp,tp,nil,c)>0
end
-- ②效果目标检查函数：确认额外卡组存在满足条件的融合怪兽并登记特召操作信息
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己额外卡组是否存在至少1只满足条件的融合怪兽
	if chk==0 then return Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_EXTRA,0,1,nil,e,tp) end
	-- 登记效果操作信息：预计从自己额外卡组特殊召唤1只怪兽
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA)
end
-- ②效果处理函数：从额外卡组守备表示特召1只融合怪兽，无效其效果并预约结束阶段回额外卡组，最后施加本回合额外卡组融合限制
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 向玩家发送选择要特殊召唤的卡的提示信息
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 从自己额外卡组选择1只满足条件的融合怪兽
	local g=Duel.SelectMatchingCard(tp,s.spfilter,tp,LOCATION_EXTRA,0,1,1,nil,e,tp)
	local tc=g:GetFirst()
	local fid=e:GetHandler():GetFieldID()
	-- 以分解步骤将所选融合怪兽表侧守备表示特殊召唤到自己场上
	if tc and Duel.SpecialSummonStep(tc,0,tp,tp,false,false,POS_FACEUP_DEFENSE) then
		-- 这个效果特殊召唤的怪兽的效果无效化，
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_DISABLE)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD)
		e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		tc:RegisterEffect(e1)
		-- 创建并注册 EFFECT_DISABLE_EFFECT 效果以无效所特召融合怪兽发动的效果，同时注意第72行存在变量名笔误
		local e2=Effect.CreateEffect(e:GetHandler())
		e2:SetType(EFFECT_TYPE_SINGLE)
		e2:SetCode(EFFECT_DISABLE_EFFECT)
		e2:SetValue(RESET_TURN_SET)
		-- 【脚本缺陷/YGO324】复制粘贴漏改变量名：此处位于配置 e2（EFFECT_DISABLE_EFFECT）的块内，却误写为 e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)；e1 已注册完成且早设置过该标志，导致 e2 实际缺少 EFFECT_FLAG_CANNOT_DISABLE 标志，应改为 e2:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e2:SetReset(RESET_EVENT+RESETS_STANDARD)
		tc:RegisterEffect(e2)
		tc:RegisterFlagEffect(id,RESET_EVENT+RESETS_STANDARD,0,1,fid)
		-- 结束阶段回到额外卡组。
		local e3=Effect.CreateEffect(e:GetHandler())
		e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
		e3:SetProperty(EFFECT_FLAG_IGNORE_IMMUNE+EFFECT_FLAG_CANNOT_DISABLE)
		e3:SetCode(EVENT_PHASE+PHASE_END)
		e3:SetCountLimit(1)
		e3:SetLabel(fid)
		e3:SetLabelObject(tc)
		e3:SetCondition(s.tdcon)
		e3:SetOperation(s.tdop)
		-- 为操作玩家注册结束阶段将所特召融合怪兽送回额外卡组的持续效果 e3
		Duel.RegisterEffect(e3,tp)
	end
	-- 完成特殊召唤步骤并统一结算召唤事件
	Duel.SpecialSummonComplete()
	-- 这个回合，自己不是融合怪兽不能从额外卡组特殊召唤。
	local e4=Effect.CreateEffect(e:GetHandler())
	e4:SetType(EFFECT_TYPE_FIELD)
	e4:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
	e4:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e4:SetTargetRange(1,0)
	e4:SetTarget(s.splimit)
	e4:SetReset(RESET_PHASE+PHASE_END)
	-- 为操作玩家注册本回合限制从额外卡组特殊召唤非融合怪兽的誓约效果 e4
	Duel.RegisterEffect(e4,tp)
end
-- 特召限制过滤函数：禁止从额外卡组特殊召唤非融合怪兽
function s.splimit(e,c)
	return not c:IsType(TYPE_FUSION) and c:IsLocation(LOCATION_EXTRA)
end
-- 结束阶段回收效果的条件函数：校验标记 id（fieldID）是否匹配，若怪兽已离场或重置则自动销毁此效果
function s.tdcon(e,tp,eg,ep,ev,re,r,rp)
	local tc=e:GetLabelObject()
	if tc:GetFlagEffectLabel(id)~=e:GetLabel() then
		e:Reset()
		return false
	else return true end
end
-- 结束阶段回收效果的处理函数：提示发动卡片动画并将该融合怪兽洗回额外卡组
function s.tdop(e,tp,eg,ep,ev,re,r,rp)
	local tc=e:GetLabelObject()
	-- 向双方玩家提示「蜃欺龙」卡片动画以表明处理不入连锁的结束阶段回收
	Duel.Hint(HINT_CARD,0,id)
	-- 将该融合怪兽送回持有者的额外卡组（对额外卡组怪兽 SEQ_DECKSHUFFLE 实际会返回额外卡组）
	Duel.SendtoDeck(tc,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)
end
