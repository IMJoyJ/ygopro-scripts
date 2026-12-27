--トリックスター・ブーケ
-- 效果：
-- 这个卡名的卡在1回合只能发动1张。
-- ①：以自己场上1只「淘气仙星」怪兽和场上1只表侧表示怪兽为对象才能发动。那只「淘气仙星」怪兽回到持有者手卡，另1只作为对象的怪兽的攻击力直到回合结束时上升回到手卡的怪兽的原本攻击力数值。
function c99890852.initial_effect(c)
	-- ①：以自己场上1只「淘气仙星」怪兽和场上1只表侧表示怪兽为对象才能发动。那只「淘气仙星」怪兽回到持有者手卡，另1只作为对象的怪兽的攻击力直到回合结束时上升回到手卡的怪兽的原本攻击力数值。【注意】第12行 SetCountLimit 缺少 +EFFECT_COUNT_CODE_OATH，未正确区分「只能发动1张」与「只能使用1次」。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_TOHAND+CATEGORY_ATKCHANGE)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET+EFFECT_FLAG_DAMAGE_STEP)
	e1:SetHintTiming(TIMING_DAMAGE_STEP)
	-- 【脚本缺陷/YGO263 确认】卡文明文为「这个卡名的卡在1回合只能发动1张」（发动次数限制），但此处写作 e1:SetCountLimit(1,99890852) 缺少 +EFFECT_COUNT_CODE_OATH；实际影响是当这张卡的发动被无效（如被神之宣告等）时仍会错误计次，导致本回合无法发动第2张同名卡，应改为 e1:SetCountLimit(1,99890852+EFFECT_COUNT_CODE_OATH)。
	e1:SetCountLimit(1,99890852)
	e1:SetTarget(c99890852.target)
	e1:SetOperation(c99890852.activate)
	c:RegisterEffect(e1)
end
-- 定义发动检查过滤函数 c99890852.filter：判断怪兽 c 可作为回手对象的「淘气仙星」怪兽，且场上除此之外另存在至少1只表侧表示怪兽。
function c99890852.filter(c,tp)
	return c99890852.thfilter(c,tp)
		-- 检查自己或对方怪兽区中是否存在除 c 以外的至少1只表侧表示怪兽。
		and Duel.IsExistingMatchingCard(Card.IsFaceup,tp,LOCATION_MZONE,LOCATION_MZONE,1,c)
end
-- 定义回手目标筛选函数 c99890852.thfilter：判定卡片是否为自己场上表侧表示、可返回手卡、不属于原本来自额外卡组的「淘气仙星」怪兽（规则上额外怪兽不能回手卡，而是回额外卡组）。
function c99890852.thfilter(c,tp)
	return c:IsFaceup() and c:IsSetCard(0xfb) and c:IsControler(tp)
		and c:IsAbleToHand() and not c:IsExtraDeckMonster()
end
-- 定义子组校验函数 c99890852.gcheck：要求选出的2只表侧表示怪兽组合 g 中，至少包含1只符合 c99890852.thfilter 的自己场上「淘气仙星」怪兽。
function c99890852.gcheck(g,tp)
	return g:IsExists(c99890852.thfilter,1,nil,tp)
end
-- 定义发动条件与对象选择函数 c99890852.target：检查存在满足 filter 的「淘气仙星」怪兽，收集场上所有表侧表示且可成为对象的怪兽，通过 SelectSubGroup 选出符合 gcheck 的2只怪兽作为对象并登记操作信息。
function c99890852.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return false end
	-- 在 chk==0 时检查自己怪兽区是否存在可成为对象、且满足 c99890852.filter 的「淘气仙星」怪兽。
	if chk==0 then return Duel.IsExistingTarget(c99890852.filter,tp,LOCATION_MZONE,0,1,nil,tp) end
	-- 获取双方怪兽区域内所有表侧表示的怪兽卡片组 g。
	local g=Duel.GetMatchingGroup(Card.IsFaceup,tp,LOCATION_MZONE,LOCATION_MZONE,nil)
	g=g:Filter(Card.IsCanBeEffectTarget,nil,e)
	-- 向自己发送选择提示信息：“请选择效果的对象”。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)  --"请选择效果的对象"
	local sg=g:SelectSubGroup(tp,c99890852.gcheck,false,2,2,tp)
	-- 将选出的2只表侧表示怪兽 sg 设置为当前连锁的对象。
	Duel.SetTargetCard(sg)
	-- 登记操作信息：声明本效果包含将1张卡返回手卡的处理（CATEGORY_TOHAND）。
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,0,0)
end
-- 定义效果处理函数 c99890852.activate：取出与连锁保持联系的对象怪兽组 g，筛选出其中符合回手条件的自己「淘气仙星」怪兽 tg（若2只都符合则让控制者选1只回手），成功回到手卡且另1只对象怪兽 tc2 仍为表侧表示时，使 tc2 攻击力直到回合结束时上升 tc1 的原本攻击力。
function c99890852.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁中所有仍与效果保持联系的对象怪兽组 g。
	local g=Duel.GetTargetsRelateToChain()
	if #g==0 then return end
	local tg=g:Filter(c99890852.thfilter,nil,tp)
	local tc1=tg:GetFirst()
	if #tg>1 then
		-- 当2只对象怪兽都满足回手条件时，向自己发送选择提示信息：“请选择要返回手牌的卡”。
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RTOHAND)  --"请选择要返回手牌的卡"
		tc1=tg:Select(tp,1,1,nil):GetFirst()
	end
	if not tc1 then return end
	local tc2=(g-tc1):GetFirst()
	-- 将选定的「淘气仙星」怪兽 tc1 以效果原因返回持有者手卡，并确认其确实已回到手卡区域。
	if Duel.SendtoHand(tc1,nil,REASON_EFFECT)~=0 and tc1:IsLocation(LOCATION_HAND)
		and tc2 and tc2:IsFaceup() then
		local atk=tc1:GetBaseAttack()
		-- 另1只作为对象的怪兽的攻击力直到回合结束时上升回到手卡的怪兽的原本攻击力数值。
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_UPDATE_ATTACK)
		e1:SetValue(atk)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		tc2:RegisterEffect(e1)
	end
end
