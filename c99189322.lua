--アルカナコール
-- 效果：
-- 选择自己场上表侧表示存在的1只名字带有「秘仪之力」的怪兽发动。把墓地存在的1只名字带有「秘仪之力」的怪兽从游戏中除外。直到结束阶段时，选择怪兽的投掷硬币所得效果变成从游戏中除外的怪兽的投掷硬币所得效果相同的效果。
function c99189322.initial_effect(c)
	-- 选择自己场上表侧表示存在的1只名字带有「秘仪之力」的怪兽发动。把墓地存在的1只名字带有「秘仪之力」的怪兽从游戏中除外。直到结束阶段时，选择怪兽的投掷硬币所得效果变成从游戏中除外的怪兽的投掷硬币所得效果相同的效果。【真实缺陷·YGO402】效果e1未调用SetCategory(CATEGORY_REMOVE)，见id 14。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetTarget(c99189322.target)
	e1:SetOperation(c99189322.activate)
	c:RegisterEffect(e1)
end
-- 过滤函数：筛选表侧表示、字段为「秘仪之力」（0x5）且带有FLAG_ID_REVERSAL_OF_FATE标记（即具有可替换硬币效果）的怪兽。
function c99189322.filter(c)
	return c:IsFaceup() and c:IsSetCard(0x5) and c:GetFlagEffect(FLAG_ID_REVERSAL_OF_FATE)~=0
end
-- 过滤函数：筛选墓地中字段为「秘仪之力」（0x5）且能够被除外的卡片。
function c99189322.rfilter(c)
	return c:IsSetCard(0x5) and c:IsAbleToRemove()
end
-- 发动目标函数：检查自己场上是否有满足filter条件的「秘仪之力」怪兽，以及双方墓地是否有满足rfilter条件的「秘仪之力」怪兽。
function c99189322.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return false end
	-- 检查自己怪兽区是否存在至少1只满足c99189322.filter条件的表侧「秘仪之力」怪兽。
	if chk==0 then return Duel.IsExistingTarget(c99189322.filter,tp,LOCATION_MZONE,0,1,nil)
		-- 同时检查双方墓地是否存在至少1只满足c99189322.rfilter条件的「秘仪之力」怪兽。
		and Duel.IsExistingTarget(c99189322.rfilter,tp,LOCATION_GRAVE,LOCATION_GRAVE,1,nil) end
	-- 向玩家提示选择表侧表示的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)  --"请选择表侧表示的卡"
	-- 让玩家从自己怪兽区选择1只满足filter条件的「秘仪之力」怪兽作为对象。
	Duel.SelectTarget(tp,c99189322.filter,tp,LOCATION_MZONE,0,1,1,nil)
	-- 向玩家提示选择要除外的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)  --"请选择要除外的卡"
	-- 让玩家从双方墓地中选择1只满足rfilter条件的「秘仪之力」怪兽作为要除外的对象。
	local g=Duel.SelectTarget(tp,c99189322.rfilter,tp,LOCATION_GRAVE,LOCATION_GRAVE,1,1,nil)
	local tc=g:GetFirst()
	-- 登记当前连锁的除外操作信息（CATEGORY_REMOVE），目标为墓地选中的那1只「秘仪之力」怪兽。
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,tc,1,tc:GetControler(),LOCATION_GRAVE)
	e:SetLabelObject(g:GetFirst())
end
-- 效果处理函数：先将墓地对象卡按效果除外，成功后把场上对象怪兽的硬币效果替换为被除外怪兽的效果，并注册结束阶段恢复原效果的延迟连续效果。【真实缺陷·YGO402】e1缺失SetCategory(CATEGORY_REMOVE)，见id 14。
function c99189322.activate(e,tp,eg,ep,ev,re,r,rp)
	local regc=e:GetLabelObject()
	-- 获取当前连锁中选取的全部对象卡片组。
	local g=Duel.GetChainInfo(0,CHAININFO_TARGET_CARDS)
	local tc=g:GetFirst()
	if tc==regc then tc=g:GetNext() end
	if not regc:IsRelateToEffect(e) then return end
	-- 【真实缺陷·YGO402】将墓地对象regc以表侧表示按效果除外，若除外失败或未进入除外区则终止处理。错误原因：发动型效果e1未调用e1:SetCategory(CATEGORY_REMOVE)，与target中已登记的SetOperationInfo(0,CATEGORY_REMOVE,...)及此处的Duel.Remove不一致。影响：依赖Effect分类判定（如相关无效/连锁检测、AI评估及静态分析）无法识别本卡含有除外效果。正确思路：在e1注册时补充e1:SetCategory(CATEGORY_REMOVE)。
	if Duel.Remove(regc,POS_FACEUP,REASON_EFFECT)==0 or not regc:IsLocation(LOCATION_REMOVED) then return end
	if tc:IsRelateToEffect(e) and tc:IsFaceup() and tc:GetFlagEffect(FLAG_ID_REVERSAL_OF_FATE)~=0 and tc:GetFlagEffect(FLAG_ID_ARCANA_COIN)~=0 then
		local cid=tc:ReplaceEffect(regc:GetOriginalCode(),RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		tc:RegisterFlagEffect(99189322,RESET_EVENT+RESETS_STANDARD+RESET_DISABLE+RESET_PHASE+PHASE_END,0,1)
		-- 直到结束阶段时，选择怪兽的投掷硬币所得效果变成从游戏中除外的怪兽的投掷硬币所得效果相同的效果。（通过注册结束阶段触发的连续效果调用rec_effect执行ResetEffect(cid,RESET_COPY)还原）
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
		e1:SetCode(EVENT_PHASE+PHASE_END)
		e1:SetCountLimit(1)
		e1:SetLabel(cid)
		e1:SetLabelObject(tc)
		e1:SetOperation(c99189322.rec_effect)
		e1:SetReset(RESET_PHASE+PHASE_END)
		-- 将结束阶段用于恢复原效果的连续效果e1注册给发动玩家tp。
		Duel.RegisterEffect(e1,tp)
	end
end
-- 结束阶段恢复效果的回调操作：若目标怪兽tc仍保有99189322标记，则调用ResetEffect(cid,RESET_COPY)重置之前替换复制的效果。
function c99189322.rec_effect(e,tp,eg,ep,ev,re,r,rp)
	local cid=e:GetLabel()
	local tc=e:GetLabelObject()
	if tc:GetFlagEffect(99189322)==0 then return end
	tc:ResetEffect(cid,RESET_COPY)
end
