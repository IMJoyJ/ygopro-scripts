--エルシャドール・アノマリリス
-- 效果：
-- 「影依」怪兽＋水属性怪兽
-- 这张卡用融合召唤才能从额外卡组特殊召唤。
-- ①：只要这张卡在怪兽区域存在，双方不能用魔法·陷阱卡的效果从手卡·墓地把怪兽特殊召唤。
-- ②：这张卡被送去墓地的场合，以自己墓地1张「影依」魔法·陷阱卡为对象才能发动。那张卡加入手卡。
function c19261966.initial_effect(c)
	c:EnableReviveLimit()
	-- 注册影依融合怪兽通用的融合素材要求：需要「影依」怪兽＋水属性怪兽。
	aux.AddFusionProcShaddoll(c,ATTRIBUTE_WATER)
	-- 这张卡用融合召唤才能从额外卡组特殊召唤。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_SINGLE)
	e2:SetProperty(EFFECT_FLAG_SINGLE_RANGE+EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e2:SetCode(EFFECT_SPSUMMON_CONDITION)
	e2:SetRange(LOCATION_EXTRA)
	e2:SetValue(c19261966.splimit)
	c:RegisterEffect(e2)
	-- ①：只要这张卡在怪兽区域存在，双方不能用魔法·陷阱卡的效果从手卡·墓地把怪兽特殊召唤。
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_FIELD)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
	e3:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e3:SetTargetRange(1,1)
	e3:SetTarget(c19261966.sumlimit)
	c:RegisterEffect(e3)
	-- ②：这张卡被送去墓地的场合，以自己墓地1张「影依」魔法·陷阱卡为对象才能发动。那张卡加入手卡。
	local e4=Effect.CreateEffect(c)
	e4:SetDescription(aux.Stringid(19261966,0))  --"加入手卡"
	e4:SetCategory(CATEGORY_TOHAND)
	e4:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e4:SetCode(EVENT_TO_GRAVE)
	e4:SetProperty(EFFECT_FLAG_CARD_TARGET+EFFECT_FLAG_DAMAGE_STEP+EFFECT_FLAG_DELAY)
	e4:SetTarget(c19261966.thtg)
	e4:SetOperation(c19261966.thop)
	c:RegisterEffect(e4)
end
-- 限制这张卡只能通过融合召唤方式特殊召唤。
function c19261966.splimit(e,se,sp,st)
	return bit.band(st,SUMMON_TYPE_FUSION)==SUMMON_TYPE_FUSION
end
-- 定义①效果的特殊召唤限制条件：禁止由魔法·陷阱卡的触发/发动型效果从手卡或墓地特殊召唤怪兽。
function c19261966.sumlimit(e,c,sump,sumtype,sumpos,targetp,se)
	-- [真实脚本缺陷/YGO389] 直接调用 se:IsActiveType(...) 而未对第7参数 se 判空；在非连锁 IsPlayerCanSpecialSummon* 等校验路径中 se 可能为 nil，导致 Lua 运行时崩溃（attempt to index local 'se'），应补上 `se and` 保护。
	return se:IsActiveType(TYPE_SPELL+TYPE_TRAP) and se:IsHasType(EFFECT_TYPE_ACTIONS)
		and c:IsLocation(LOCATION_GRAVE+LOCATION_HAND) and c:IsType(TYPE_MONSTER)
end
-- 过滤函数：筛选卡名带有「影依」字段（0x9d）、属于魔法或陷阱卡且可以加入手卡的卡片。
function c19261966.thfilter(c)
	return c:IsSetCard(0x9d) and c:IsType(TYPE_SPELL+TYPE_TRAP) and c:IsAbleToHand()
end
-- ②效果的目标函数：在发动时检查并选择自己墓地1张符合条件的「影依」魔法·陷阱卡作为对象，并登记回手卡操作信息。
function c19261966.thtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_GRAVE) and chkc:IsControler(tp) and c19261966.thfilter(chkc) end
	-- 发动条件检查：确认自己墓地中存在至少1张可作为对象的「影依」魔法·陷阱卡。
	if chk==0 then return Duel.IsExistingTarget(c19261966.thfilter,tp,LOCATION_GRAVE,0,1,nil) end
	-- 向自己玩家发送选择卡片提示：“请选择要加入手牌的卡”。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
	-- 让自己在自己墓地选择1张「影依」魔法·陷阱卡并设为连锁对象。
	local g=Duel.SelectTarget(tp,c19261966.thfilter,tp,LOCATION_GRAVE,0,1,1,nil)
	-- 设置当前连锁的回手卡操作信息，指定对象为已选的1张卡。
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,g,1,0,0)
end
-- ②效果的处理函数：若发动时指定的对象仍与本效果保持联系，则将其加入自己手卡。
function c19261966.thop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁指定的唯一对象卡。
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) then
		-- 将对象卡以效果原因加入其持有者手卡。
		Duel.SendtoHand(tc,nil,REASON_EFFECT)
	end
end
