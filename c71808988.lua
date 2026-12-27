--ブルーアイズ・トゥーン・アルティメットドラゴン
-- 效果：
-- 「青眼卡通龙」＋卡通怪兽×2
-- 让自己的手卡·场上·墓地的上记的卡回到卡组·额外卡组的场合才能特殊召唤。
-- ①：自己的卡通怪兽可以直接攻击。
-- ②：1回合1次，自己主要阶段才能发动。把1张「卡通」卡或者有那卡名记述的卡从自己墓地加入手卡。
-- ③：自己的卡通怪兽被攻击的伤害计算时才能发动。那只怪兽直到伤害步骤结束时除外。
local s,id,o=GetID()
-- 初始化卡片效果：设置苏生限制、注册融合素材及接触融合手续，并注册特殊召唤限制①②③效果
function s.initial_effect(c)
	c:EnableReviveLimit()
	-- 注册融合素材卡名列表：声明卡号 53183600 为本卡记述的素材卡名
	aux.AddMaterialCodeList(c,53183600)
	-- 注册效果文本中提及的系列怪兽列表：「卡通」（0x62）
	aux.AddSetNameMonsterList(c,0x62)
	-- 注册融合召唤手续：「青眼卡通龙」（53183600）1只＋满足 s.ffilter 的卡通怪兽2只（允许融合替代素材）
	aux.AddFusionProcFunFun(c,aux.FilterBoolFunction(Card.IsFusionCode,53183600),s.ffilter,2,true)
	-- 注册接触融合手续：可将自己手卡·怪兽区·墓地满足条件的素材送回卡组/额外卡组以特殊召唤
	aux.AddContactFusionProcedure(c,s.cfilter,LOCATION_HAND+LOCATION_MZONE+LOCATION_GRAVE,0,aux.ContactFusionSendToDeck(c))
	-- 「让自己的手卡·场上·墓地的上记的卡回到卡组·额外卡组的场合才能特殊召唤。」
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e1:SetCode(EFFECT_SPSUMMON_CONDITION)
	c:RegisterEffect(e1)
	-- 「①：自己的卡通怪兽可以直接攻击。」
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD)
	e2:SetCode(EFFECT_DIRECT_ATTACK)
	e2:SetRange(LOCATION_MZONE)
	e2:SetTargetRange(LOCATION_MZONE,0)
	-- 限定该直接攻击效果仅适用于自己场上拥有卡通类型（TYPE_TOON）的怪兽
	e2:SetTarget(aux.TargetBoolFunction(Card.IsType,TYPE_TOON))
	c:RegisterEffect(e2)
	-- 「②：1回合1次，自己主要阶段才能发动。把1张「卡通」卡或者有那卡名记述的卡从自己墓地加入手卡。」
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,1))  --"回收"
	e3:SetCategory(CATEGORY_TOHAND)
	e3:SetType(EFFECT_TYPE_IGNITION)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCountLimit(1)
	e3:SetTarget(s.thtg)
	e3:SetOperation(s.thop)
	c:RegisterEffect(e3)
	-- 「③：自己的卡通怪兽被攻击的伤害计算时才能发动。那只怪兽直到伤害步骤结束时除外。」
	local e4=Effect.CreateEffect(c)
	e4:SetDescription(aux.Stringid(id,2))  --"除外"
	e4:SetCategory(CATEGORY_REMOVE)
	e4:SetType(EFFECT_TYPE_TRIGGER_O+EFFECT_TYPE_FIELD)
	e4:SetCode(EVENT_PRE_DAMAGE_CALCULATE)
	e4:SetRange(LOCATION_MZONE)
	e4:SetCondition(s.rmcon)
	e4:SetTarget(s.rmtg)
	e4:SetOperation(s.rmop)
	c:RegisterEffect(e4)
end
-- 接触融合素材过滤函数：筛选卡号视作 53183600 或属于怪兽且可作为代价回卡组/额外卡组的卡
function s.cfilter(c)
	return (c:IsFusionCode(53183600) or c:IsType(TYPE_MONSTER))
		and c:IsAbleToDeckOrExtraAsCost()
end
-- 融合素材过滤函数：判定怪兽是否为卡通怪兽（此处存在 YGO318 缺陷，应改用 IsFusionType）
function s.ffilter(c)
	-- 【静态诊断 YGO318 / 真实脚本缺陷】s.ffilter 被传入 aux.AddFusionProcFunFun 作为融合素材过滤，却使用了通用谓词 c:IsType(TYPE_TOON) 而非素材专用接口 c:IsFusionType(TYPE_TOON)。ocgcore 中 IsFusionType 调用 get_fusion_type() 以兼容融合素材类型变更/追加效果，用 IsType 会遗漏此类效果。正确思路：改为 return c:IsFusionType(TYPE_TOON)
	return c:IsType(TYPE_TOON)
end
-- 回收过滤函数：筛选自己墓地中可加入手卡的「卡通」卡、记述「卡通」系列怪兽的卡或记述「卡通世界」（15259703）的卡
function s.thfilter(c)
	-- 检查卡片是否属于「卡通」字段（0x62）、记述了「卡通」系列怪兽，或记述了卡号 15259703
	return (c:IsSetCard(0x62) or aux.IsSetNameMonsterListed(c,0x62) or aux.IsCodeListed(c,15259703))
		and c:IsAbleToHand()
end
-- ②效果发动检查函数：确认自己墓地存在可回收的目标卡并登记加入手卡操作信息
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动条件检查：确认自己墓地至少有1张满足 s.thfilter 的卡
	if chk==0 then return Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_GRAVE,0,1,nil) end
	-- 设置当前连锁的加入手卡操作信息（不取对象，目标玩家自己，位置墓地，数量1）
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_GRAVE)
end
-- ②效果处理函数：考虑王家长眠之谷影响，从自己墓地选1张卡加入手卡并向对方确认
function s.thop(e,tp,eg,ep,ev,re,r,rp)
	-- 提示玩家选择要加入手牌的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
	-- 从自己墓地选择1张满足 s.thfilter 且不受王家长眠之谷限制的卡
	local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.thfilter),tp,LOCATION_GRAVE,0,1,1,nil)
	if #g>0 then
		-- 将选中的卡以效果原因加入持有者手卡
		Duel.SendtoHand(g,nil,REASON_EFFECT)
		-- 向对方玩家确认刚加入手卡的卡
		Duel.ConfirmCards(1-tp,g)
	end
end
-- ③效果发动条件：对方怪兽攻击自己场上的卡通怪兽时成立，并用 LabelObject 记录被攻击的怪兽
function s.rmcon(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前战斗中的攻击怪兽
	local a=Duel.GetAttacker()
	local d=a:GetBattleTarget()
	e:SetLabelObject(d)
	return a:IsControler(1-tp) and d and d:IsType(TYPE_TOON) and d:IsControler(tp)
end
-- ③效果发动检查函数：确认被攻击怪兽可被除外，将其设为广义对象并登记除外操作信息
function s.rmtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetLabelObject():IsAbleToRemove() end
	-- 将 LabelObject 记录的被攻击怪兽设为当前连锁关联对象（不取对象）
	Duel.SetTargetCard(e:GetLabelObject())
	-- 设置当前连锁的除外操作信息（对象为被攻击怪兽，数量1）
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,e:GetLabelObject(),1,0,0)
end
-- ③效果处理函数：若被攻击怪兽仍与战斗和连锁关联则暂时除外，并登记伤害步骤结束时归还效果
function s.rmop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local tc=e:GetLabelObject()
	if tc:IsRelateToBattle() and tc:IsRelateToChain() then
		-- 以效果和暂时除外原因（REASON_EFFECT+REASON_TEMPORARY）将该怪兽除外，成功时返回非0
		if Duel.Remove(tc,0,REASON_EFFECT+REASON_TEMPORARY)~=0 then
			tc:RegisterFlagEffect(id,RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END,0,1)
			-- 「那只怪兽直到伤害步骤结束时除外。」（通过注册伤害步骤结束时触发的全局持续效果将怪兽返回场上）
			local e1=Effect.CreateEffect(c)
			e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
			e1:SetCode(EVENT_DAMAGE_STEP_END)
			e1:SetReset(RESET_PHASE+PHASE_END)
			e1:SetLabelObject(tc)
			e1:SetCountLimit(1)
			e1:SetCondition(s.retcon)
			e1:SetOperation(s.retop)
			-- 为发动玩家注册伤害步骤结束时归还怪兽的全局持续效果
			Duel.RegisterEffect(e1,tp)
		end
	end
end
-- 归还条件函数：确认被暂除的怪兽仍带有本次登记的 FlagEffect 标识（未曾再次离场）
function s.retcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetLabelObject():GetFlagEffect(id)~=0
end
-- 归还处理函数：将该怪兽返回到原先场上的位置
function s.retop(e,tp,eg,ep,ev,re,r,rp)
	-- 调用 Duel.ReturnToField 将被暂时除外的怪兽返回场上
	Duel.ReturnToField(e:GetLabelObject())
end
