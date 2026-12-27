--死霊操りしパペットマスター
-- 效果：
-- ①：这张卡上级召唤成功时，支付2000基本分，以自己墓地2只恶魔族怪兽为对象才能发动。那些恶魔族怪兽特殊召唤。这个效果特殊召唤的怪兽在这个回合不能攻击。
function c41442341.initial_effect(c)
	-- ①：这张卡上级召唤成功时，支付2000基本分，以自己墓地2只恶魔族怪兽为对象才能发动。那些恶魔族怪兽特殊召唤。这个效果特殊召唤的怪兽在这个回合不能攻击。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(41442341,0))  --"特殊召唤"
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetCode(EVENT_SUMMON_SUCCESS)
	e1:SetCondition(c41442341.spcon)
	e1:SetCost(c41442341.spcost)
	e1:SetTarget(c41442341.sptg)
	e1:SetOperation(c41442341.spop)
	c:RegisterEffect(e1)
end
-- 发动条件：确认这张卡是通过上级召唤（ADVANCE）方式召唤成功的
function c41442341.spcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsSummonType(SUMMON_TYPE_ADVANCE)
end
-- 发动代价函数：检查并在发动时支付2000点基本分
function c41442341.spcost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查操作玩家是否有足够的基本分以支付2000点代价
	if chk==0 then return Duel.CheckLPCost(tp,2000) end
	-- 让操作玩家支付2000点基本分
	Duel.PayLPCost(tp,2000)
end
-- 过滤函数：筛选恶魔族且能被当前效果通常特殊召唤的怪兽
function c41442341.filter(c,e,tp)
	return c:IsRace(RACE_FIEND) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- 目标选择与检查函数：校验对象转移条件、检查【青眼精灵龙】(59822133)限制及己方怪兽区空位和墓地目标数量
function c41442341.sptg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsControler(tp) and chkc:IsLocation(LOCATION_GRAVE) and c41442341.filter(chkc,e,tp) end
	-- 检测【青眼精灵龙】(59822133)的怪兽效果是否生效中。禁止双方同时特殊召唤2只以上怪兽
	if chk==0 then return not Duel.IsPlayerAffectedByEffect(tp,59822133)
		-- 检查自己怪兽区域是否有至少2个可用空位（大于1）
		and Duel.GetLocationCount(tp,LOCATION_MZONE)>1
		-- 检查自己墓地是否存在至少2只满足过滤条件的可作为对象的恶魔族怪兽
		and Duel.IsExistingTarget(c41442341.filter,tp,LOCATION_GRAVE,0,2,nil,e,tp) end
	-- 向玩家发送选择要特殊召唤的卡的提示信息
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 从自己墓地选择2只符合条件的恶魔族怪兽作为效果对象
	local g=Duel.SelectTarget(tp,c41442341.filter,tp,LOCATION_GRAVE,0,2,2,nil,e,tp)
	-- 登记效果操作信息：预计从墓地特殊召唤所选的2只怪兽
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,g,2,0,0)
end
-- 效果处理函数：根据可用怪兽区空位与关联对象特殊召唤墓地怪兽，并赋予其本回合不能攻击的限制
function c41442341.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取操作玩家当前怪兽区域的可用空位数
	local ft=Duel.GetLocationCount(tp,LOCATION_MZONE)
	if ft<=0 then return end
	-- 获取当前连锁发动时指定的所有对象卡片组
	local g=Duel.GetChainInfo(0,CHAININFO_TARGET_CARDS)
	-- 【脚本缺陷/YGO391】仅过滤了 IsRelateToEffect 而未复检恶魔族（RACE_FIEND）：卡文处理句再次限定「那些恶魔族怪兽」，连锁发动《不死世界》等改变种族效果时，已非恶魔族的对象仍会被违规特殊召唤；应改用同时校验 IsRelateToEffect 和 IsRace(RACE_FIEND) 的过滤函数
	local fg=g:Filter(Card.IsRelateToEffect,nil,e)
	-- 检测【青眼精灵龙】(59822133)的怪兽效果是否生效中。禁止双方同时特殊召唤2只以上怪兽
	if fg:GetCount()>1 and Duel.IsPlayerAffectedByEffect(tp,59822133) then return end
	-- 向玩家发送选择要特殊召唤的卡的提示信息
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	if fg:GetCount()>1 and ft==1 then fg=fg:Select(tp,1,1,nil) end
	local tc=fg:GetFirst()
	while tc do
		-- 逐一将筛选出的目标怪兽以表侧表示特殊召唤到自己场上（分解步骤以便附带效果）
		Duel.SpecialSummonStep(tc,0,tp,tp,false,false,POS_FACEUP)
		-- 这个效果特殊召唤的怪兽在这个回合不能攻击。
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_CANNOT_ATTACK)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		tc:RegisterEffect(e1)
		tc=fg:GetNext()
	end
	-- 完成所有特殊召唤步骤并统一结算召唤相关事件
	Duel.SpecialSummonComplete()
end
